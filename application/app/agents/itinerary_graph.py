"""Itinerary planning pipeline — a dedicated LangGraph for structured trip generation.

Flow:  drafter → validator → enricher → budget → END

drafter  : vector search + KG gather → LLM with_structured_output → DayPlan list
validator: deterministic altitude + permit checks, no LLM
enricher : KG queries for accommodation + transport per day, no LLM
budget   : cost rollup + over-budget warning, no LLM
"""

from __future__ import annotations

from langchain_core.messages import AIMessage, HumanMessage, SystemMessage
from langchain_openai import ChatOpenAI
from langgraph.graph import END, StateGraph

from app.agents.planning_state import ItineraryDraft, PlanningState
from app.config import get_settings
from app.tools.permit_checker import check_permits
from app.tools.planner_tools import (
    find_accommodation_in_area,
    find_activities_by_interest,
    find_transport_between,
    get_area_info,
)

# ---------------------------------------------------------------------------
# Constants
# ---------------------------------------------------------------------------
_MEAL_COST: dict[str, float] = {
    "budget": 12.0,
    "balanced": 22.0,
    "comfort": 40.0,
    "luxury": 70.0,
}

_DRAFTER_SYSTEM = """\
You are an expert Nepal travel planner. Create a detailed day-by-day itinerary.

You will be given:
- User profile (days, budget, fitness, interests, style)
- Candidate activities with their KG IDs, area, altitude, duration, price, and best seasons

Output rules:
1. Use the EXACT activity IDs and area IDs from the provided candidates.
2. Group activities in the same area on consecutive days — minimise backtracking.
3. Never gain more than 600 m of altitude in a single day; insert rest days at altitude.
4. For activities with duration_days > 1, span that activity across multiple days
   (repeat the activity_id in each of those days).
5. Keep the total estimated daily cost roughly within the daily budget.
6. Include 1-2 transit-only days (no activities) when moving between distant regions.
7. Balance the user's stated interests across the whole trip.
8. altitude_m for a day = the area's typical altitude (use max_altitude_m of activities there as a proxy).
"""


# ---------------------------------------------------------------------------
# Node: drafter
# ---------------------------------------------------------------------------
def _drafter_node(state: PlanningState) -> dict:
    """Gather activity candidates, then call LLM with structured output."""
    # 1. Fetch candidate activities via vector + KG
    candidates: list[dict] = find_activities_by_interest.invoke(
        {"interests": state["interests"], "fitness": state["fitness"], "top_k": 25}
    )

    # 2. Get starting area context
    start_info = get_area_info.invoke({"area_id": state["start_location"]})

    # 3. Build activity catalogue string for the prompt
    catalogue = "\n".join(
        f"  • ID={a['id']} | {a['name']} | area_id={a.get('area_id','?')} "
        f"({a.get('area_name','?')}) | alt={a.get('max_altitude_m',0)}m "
        f"| {a.get('duration_days',1)}d | {a.get('difficulty','?')} "
        f"| ${a.get('price_usd',0)} | seasons={a.get('best_seasons',[])} "
        f"| permits={a.get('permits_required',[])}"
        for a in candidates
    )

    daily_budget = state["budget_usd"] / max(state["days"], 1)
    user_prompt = (
        f"Plan a {state['days']}-day Nepal trip.\n"
        f"Budget: ${state['budget_usd']:.0f} total (~${daily_budget:.0f}/day)\n"
        f"Style: {state['style']} | Fitness: {state['fitness']}\n"
        f"Interests: {', '.join(state['interests'])}\n"
        f"Dietary: {state['dietary'] or 'no restrictions'}\n"
        f"Starting location: {start_info.get('name', state['start_location'])} "
        f"(ID: {state['start_location']})\n\n"
        f"Available activities:\n{catalogue or '(none matched — use your knowledge of Nepal)'}\n\n"
        f"Generate a {state['days']}-day itinerary."
    )

    s = get_settings()
    llm = ChatOpenAI(model=s.openai_model, temperature=0.3, api_key=s.openai_api_key)
    draft: ItineraryDraft = llm.with_structured_output(ItineraryDraft).invoke(
        [SystemMessage(content=_DRAFTER_SYSTEM), HumanMessage(content=user_prompt)]
    )

    return {
        "candidate_activities": candidates,
        "draft_days": [d.model_dump() for d in draft.days],
        "title": draft.title,
        "summary": draft.summary,
        "messages": [AIMessage(content=f"Itinerary drafted: {draft.title}")],
    }


# ---------------------------------------------------------------------------
# Node: validator
# ---------------------------------------------------------------------------
def _validator_node(state: PlanningState) -> dict:
    """Deterministic checks — altitude progression and permit collection."""
    days = state["draft_days"]
    warnings: list[str] = []
    permits: list[dict] = []
    seen_acts: set[str] = set()

    prev_alt = 0
    for day in days:
        alt = day.get("altitude_m", 0)
        day_num = day.get("day", "?")

        if prev_alt > 0 and alt > 0 and (alt - prev_alt) > 600:
            warnings.append(
                f"Day {day_num}: altitude jump {prev_alt}m → {alt}m "
                f"({alt - prev_alt}m) exceeds safe 600 m/day limit. "
                "Add an acclimatisation rest day."
            )
        if alt > 0:
            prev_alt = alt

        for act_id in day.get("activity_ids", []):
            if act_id in seen_acts:
                continue
            seen_acts.add(act_id)
            for p in check_permits.invoke({"activity_id": act_id}):
                if "name" in p and p not in permits:
                    permits.append(p)

    max_alt = max((d.get("altitude_m", 0) for d in days), default=0)
    if max_alt > 5000:
        warnings.append(
            f"Trip reaches {max_alt} m. Carry Diamox; know HAPE/HACE symptoms; "
            "be ready to descend immediately at any sign of severe altitude sickness."
        )
    elif max_alt > 3500:
        warnings.append(
            f"Trip reaches {max_alt} m. Stay well hydrated and watch for AMS symptoms "
            "(headache, nausea, dizziness)."
        )

    return {"constraint_warnings": warnings, "permits_needed": permits}


# ---------------------------------------------------------------------------
# Node: enricher
# ---------------------------------------------------------------------------
def _enricher_node(state: PlanningState) -> dict:
    """Fill accommodation and transport for each day via KG queries."""
    days = state["draft_days"]
    daily_budget = state["budget_usd"] / max(state["days"], 1)
    acc_budget = daily_budget * 0.35  # ~35 % of daily budget for accommodation

    enriched: list[dict] = []
    for i, day in enumerate(days):
        day = dict(day)

        # Accommodation — always query KG; only keep LLM-provided value as fallback
        area_id = day.get("area_id", "")
        if area_id:
            acc = find_accommodation_in_area.invoke(
                {"area_id": area_id, "max_price_per_night": acc_budget, "style": state["style"]}
            )
            if acc and "id" in acc[0]:
                day["accommodation_id"] = acc[0]["id"]
                day["accommodation_name"] = acc[0].get("name", "")
                day["accommodation_cost_usd"] = float(acc[0].get("price_low", 0) or 0)

        # Transport from previous area
        if i > 0:
            prev_area = days[i - 1].get("area_id", "")
            if prev_area and area_id and prev_area != area_id:
                transport = find_transport_between.invoke(
                    {"from_id": prev_area, "to_id": area_id}
                )
                if transport:
                    t = transport[0]
                    if "id" in t:
                        day["transport_from_prev"] = t.get("name", "")
                        day["transport_cost_usd"] = float(t.get("price_usd") or 0)
                    elif "info" in t:
                        day["transport_from_prev"] = t["info"]

        enriched.append(day)

    return {"draft_days": enriched}


# ---------------------------------------------------------------------------
# Node: budget
# ---------------------------------------------------------------------------
def _budget_node(state: PlanningState) -> dict:
    """Sum per-day costs and emit an over-budget warning if needed."""
    meal_cost = _MEAL_COST.get(state.get("style", "balanced"), 22.0)
    act_price_by_id = {
        a["id"]: float(a.get("price_usd", 0) or 0)
        for a in state.get("candidate_activities", [])
    }

    total = 0.0
    for day in state["draft_days"]:
        act_cost = sum(act_price_by_id.get(aid, 0) for aid in day.get("activity_ids", []))
        acc_cost = float(day.get("accommodation_cost_usd", 0) or 0)
        trn_cost = float(day.get("transport_cost_usd", 0) or 0)
        total += act_cost + acc_cost + trn_cost + meal_cost

    warnings = list(state.get("constraint_warnings", []))
    budget = state.get("budget_usd", 0)
    if budget and total > budget:
        over_pct = (total - budget) / budget * 100
        warnings.append(
            f"Estimated cost ${total:.0f} is {over_pct:.0f}% over your ${budget:.0f} budget. "
            "Consider shorter treks, budget lodges, or removing pricier activities."
        )

    return {"total_cost_usd": round(total, 2), "constraint_warnings": warnings}


# ---------------------------------------------------------------------------
# Graph wiring
# ---------------------------------------------------------------------------
def build_itinerary_graph():
    g = StateGraph(PlanningState)
    g.add_node("drafter", _drafter_node)
    g.add_node("validator", _validator_node)
    g.add_node("enricher", _enricher_node)
    g.add_node("budget", _budget_node)

    g.set_entry_point("drafter")
    g.add_edge("drafter", "validator")
    g.add_edge("validator", "enricher")
    g.add_edge("enricher", "budget")
    g.add_edge("budget", END)

    return g.compile()


_graph = None


def get_itinerary_graph():
    global _graph
    if _graph is None:
        _graph = build_itinerary_graph()
    return _graph
