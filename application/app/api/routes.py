from fastapi import APIRouter
from langchain_core.messages import HumanMessage

from app.db.neo4j_client import get_neo4j
from app.agents.graph import get_graph
from app.agents.itinerary_graph import get_itinerary_graph
from app.schemas.chat import ChatRequest, ChatResponse, ChatMessage
from app.schemas.trip import TripPlanRequest, TripPlanResponse, TripDay
from app.schemas.search import SearchRequest, SearchResponse, SearchResult
from app.tools.vector_search import vector_search
from app.tools.emergency_dispatch import emergency_assessment
from app.tools.sqlite_tool import save_trip

router = APIRouter()

GRAPH_RECURSION_LIMIT = 20


# ---------------------------------------------------------------------------
# Health
# ---------------------------------------------------------------------------
@router.get("/health")
def health():
    neo4j_ok = get_neo4j().verify_connectivity()
    nodes = get_neo4j().node_count() if neo4j_ok else 0
    rels = get_neo4j().relationship_count() if neo4j_ok else 0

    return {
        "status": "ok",
        "neo4j": {
            "connected": neo4j_ok,
            "nodes": nodes,
            "relationships": rels,
        },
    }


# ---------------------------------------------------------------------------
# Chat — main conversational endpoint (runs full LangGraph pipeline)
# ---------------------------------------------------------------------------
@router.post("/chat", response_model=ChatResponse)
def chat(req: ChatRequest):
    graph = get_graph()

    result = graph.invoke({
        "messages": [HumanMessage(content=req.message)],
        "user_id": req.user_id,
        "preferences": req.preferences,
        "current_location": req.current_location,
        "trip_dates": {},
        "intent": "",
        "kg_results": [],
        "vector_results": [],
        "itinerary": [],
        "alerts": [],
        "next_agent": "",
    }, config={"recursion_limit": GRAPH_RECURSION_LIMIT})

    # Extract last AI message
    ai_content = "I'm not sure how to help with that. Could you rephrase?"
    for m in reversed(result.get("messages", [])):
        if hasattr(m, "type") and m.type == "ai" and m.content:
            ai_content = m.content
            break

    return ChatResponse(
        user_id=req.user_id,
        message=ChatMessage(role="assistant", content=ai_content),
    )


# ---------------------------------------------------------------------------
# Trip planning — agentic RAG pipeline
# ---------------------------------------------------------------------------
@router.post("/trips/plan", response_model=TripPlanResponse)
def plan_trip(req: TripPlanRequest):
    graph = get_itinerary_graph()

    initial_state = {
        "messages": [HumanMessage(content=f"Plan my {req.days}-day Nepal trip")],
        "user_id": req.user_id,
        "days": req.days,
        "budget_usd": req.budget_usd,
        "style": req.style,
        "fitness": req.fitness,
        "dietary": req.dietary,
        "interests": req.interests,
        "start_location": req.start_location,
        "candidate_activities": [],
        "draft_days": [],
        "title": "",
        "summary": "",
        "constraint_warnings": [],
        "permits_needed": [],
        "total_cost_usd": 0.0,
    }

    result = graph.invoke(initial_state, config={"recursion_limit": GRAPH_RECURSION_LIMIT})

    # Map internal DayPlan dicts to the API TripDay schema
    itinerary = [
        TripDay(
            day=d["day"],
            area_id=d.get("area_id", ""),
            location=d.get("area_name", ""),
            altitude_m=d.get("altitude_m", 0),
            is_rest_day=d.get("is_rest_day", False),
            activity_ids=d.get("activity_ids", []),
            activities=d.get("activity_names", []),
            daily_theme=d.get("daily_theme", ""),
            accommodation=d.get("accommodation_name", ""),
            accommodation_cost_usd=d.get("accommodation_cost_usd", 0.0),
            transport_from_prev=d.get("transport_from_prev", ""),
            transport_cost_usd=d.get("transport_cost_usd", 0.0),
            estimated_cost_usd=d.get("estimated_cost_usd", 0.0),
            notes=d.get("notes", ""),
        )
        for d in result.get("draft_days", [])
    ]

    # Persist to SQLite
    save_result = save_trip.invoke({
        "user_id": req.user_id,
        "title": result.get("title", "Nepal Trip"),
        "summary": result.get("summary", ""),
        "itinerary": [i.model_dump() for i in itinerary],
    })

    return TripPlanResponse(
        trip_id=save_result.get("trip_id"),
        user_id=req.user_id,
        title=result.get("title", "Nepal Trip"),
        summary=result.get("summary", ""),
        days=req.days,
        total_cost_usd=result.get("total_cost_usd", 0.0),
        permits_needed=result.get("permits_needed", []),
        itinerary=itinerary,
        alerts=result.get("constraint_warnings", []),
    )


# ---------------------------------------------------------------------------
# Search — hybrid vector + KG search
# ---------------------------------------------------------------------------
@router.get("/search")
def search(q: str, collection: str = "places", top_k: int = 5):
    results = vector_search.invoke({
        "query": q,
        "collection_name": collection,
        "top_k": top_k,
    })

    return SearchResponse(
        query=q,
        results=[
            SearchResult(
                id=r.get("id", ""),
                text=r.get("text", ""),
                metadata=r.get("metadata", {}),
                score=r.get("distance"),
            )
            for r in results
        ],
        total=len(results),
    )


# ---------------------------------------------------------------------------
# Emergency
# ---------------------------------------------------------------------------
@router.post("/emergency")
def emergency(location_id: str, condition: str):
    result = emergency_assessment.invoke({
        "location_id": location_id,
        "condition": condition,
    })
    return result
