from fastapi import APIRouter
from langchain_core.messages import HumanMessage

from app.db.neo4j_client import get_neo4j
from app.agents.graph import get_graph
from app.schemas.chat import ChatRequest, ChatResponse, ChatMessage
from app.schemas.trip import TripPlanRequest, TripPlanResponse
from app.schemas.search import SearchRequest, SearchResponse, SearchResult
from app.tools.vector_search import vector_search
from app.tools.emergency_dispatch import emergency_assessment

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
# Trip planning — dedicated endpoint
# ---------------------------------------------------------------------------
@router.post("/trips/plan")
def plan_trip(req: TripPlanRequest):
    graph = get_graph()

    prompt = (
        f"Plan a {req.days}-day trip to Nepal. "
        f"Budget: ${req.budget_usd}. Style: {req.style}. "
        f"Fitness level: {req.fitness}. "
        f"Starting from: {req.start_location}. "
    )
    if req.dietary:
        prompt += f"Dietary needs: {req.dietary}. "
    if req.interests:
        prompt += f"Interests: {', '.join(req.interests)}. "

    result = graph.invoke({
        "messages": [HumanMessage(content=prompt)],
        "user_id": req.user_id,
        "preferences": {
            "budget_usd": req.budget_usd,
            "style": req.style,
            "fitness": req.fitness,
            "dietary": req.dietary,
            "interests": req.interests,
        },
        "current_location": req.start_location,
        "trip_dates": {"days": req.days},
        "intent": "",
        "kg_results": [],
        "vector_results": [],
        "itinerary": [],
        "alerts": [],
        "next_agent": "",
    }, config={"recursion_limit": GRAPH_RECURSION_LIMIT})

    ai_content = ""
    for m in reversed(result.get("messages", [])):
        if hasattr(m, "type") and m.type == "ai" and m.content:
            ai_content = m.content
            break

    return {
        "user_id": req.user_id,
        "days": req.days,
        "plan": ai_content,
        "itinerary": result.get("itinerary", []),
        "alerts": result.get("alerts", []),
    }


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
