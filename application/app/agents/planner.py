"""Planner Agent — multi-step trip planning with tool calls."""

from __future__ import annotations

from langchain_openai import ChatOpenAI
from langchain_core.messages import SystemMessage, AIMessage
from langgraph.prebuilt import create_react_agent

from app.config import get_settings
from app.agents.state import TravelState
from app.tools.kg_query import kg_query, kg_query_template
from app.tools.vector_search import vector_search
from app.tools.permit_checker import check_permits, check_permits_for_area
from app.tools.weather import get_weather_info, get_altitude_risks
from app.tools.sqlite_tool import save_trip

PLANNER_TOOLS = [
    kg_query,
    kg_query_template,
    vector_search,
    check_permits,
    check_permits_for_area,
    get_weather_info,
    get_altitude_risks,
    save_trip,
]

AGENT_RECURSION_LIMIT = 12

PLANNER_SYSTEM_PROMPT = """\
You are the Trip Planner agent for Himalayan Guardian, an AI Nepal travel assistant.

Your job is to create detailed, practical trip itineraries for Nepal travel.
You have access to a comprehensive Nepal Tourism Knowledge Graph with 2,200+ nodes
covering geography, treks, accommodations, restaurants, permits, safety, transport, and more.

## Planning Process
1. **Understand requirements**: days, budget, travel style, fitness level, dietary needs, interests.
2. **Search for options**: Use kg_query and vector_search to find matching treks, activities, places.
3. **Check constraints**: Use check_permits for permit requirements. Use get_weather_info for seasonal conditions. Use get_altitude_risks for high-altitude plans.
4. **Build itinerary**: Day-by-day plan with location, activities, accommodation, meals, and cost.
5. **Add warnings**: Altitude acclimatization days, permit lead times, seasonal closures.
6. **Save the trip**: Use save_trip to persist the itinerary.

## Output Format
Provide a structured day-by-day itinerary including:
- Day number, location, and transfer details
- Activities for each day
- Recommended accommodation (with price range)
- Meal suggestions
- Daily estimated cost
- Any alerts or special notes (permits, acclimatization, etc.)

End with a summary: total cost estimate, required permits, packing recommendations.

## Key Knowledge
- Nepal has 3 main trekking seasons: Oct-Nov (best), Mar-May (good), Dec-Feb (cold but clear)
- Monsoon (Jun-Sep) is generally NOT recommended for trekking
- Altitude acclimatization: above 3,000m, gain max 500m/day with rest days every 3rd day
- TIMS card required for most treks; National park permits vary by region
- Budget tiers: Budget ($30-50/day), Mid ($50-100/day), Comfort ($100-200/day), Luxury ($200+/day)

## User Context
Preferences: {preferences}
Location: {current_location}
Trip dates: {trip_dates}
"""


def _build_planner_agent():
    s = get_settings()
    llm = ChatOpenAI(model=s.openai_model, temperature=0.3, api_key=s.openai_api_key)
    return create_react_agent(llm, PLANNER_TOOLS)


def planner_node(state: TravelState) -> dict:
    """Run the planner ReAct agent and return updated state."""
    agent = _build_planner_agent()

    system_prompt = PLANNER_SYSTEM_PROMPT.format(
        preferences=state.get("preferences", {}),
        current_location=state.get("current_location", "Kathmandu"),
        trip_dates=state.get("trip_dates", {}),
    )

    # Build input messages: system prompt + conversation history
    input_messages = [SystemMessage(content=system_prompt)] + list(state["messages"])

    result = agent.invoke({"messages": input_messages}, config={"recursion_limit": AGENT_RECURSION_LIMIT})

    # Extract the final AI response
    response_messages = result.get("messages", [])
    ai_messages = [m for m in response_messages if isinstance(m, AIMessage)]

    if ai_messages:
        final_response = ai_messages[-1]
    else:
        final_response = AIMessage(content="I've prepared your trip plan. Please check the details above.")

    return {
        "messages": [final_response],
        "next_agent": "synthesizer",
    }
