"""LangGraph compilation — wires Router → Specialist agents → END."""

from __future__ import annotations

from langchain_openai import ChatOpenAI
from langchain_core.messages import SystemMessage, AIMessage
from langgraph.graph import StateGraph, END

from app.config import get_settings
from app.agents.state import TravelState
from app.agents.router import router_node
from app.agents.planner import planner_node
from app.agents.search_agent import search_node
from app.agents.emergency_agent import emergency_node


# ---------------------------------------------------------------------------
# General chat node (no tools, just LLM response)
# ---------------------------------------------------------------------------
GENERAL_CHAT_PROMPT = """\
You are Himalayan Guardian, a friendly and knowledgeable AI travel assistant
specializing in Nepal. You can help with trip planning, finding places,
safety information, and general Nepal travel questions.

If the user asks something you can help with, respond warmly. If they need
trip planning, searching for places, or emergency help, let them know you
can assist with those — they just need to ask.

Keep responses concise, friendly, and helpful. Share interesting Nepal facts
when appropriate.
"""


def general_chat_node(state: TravelState) -> dict:
    """Handle casual conversation / general queries."""
    s = get_settings()
    llm = ChatOpenAI(model=s.openai_model, temperature=0.7, api_key=s.openai_api_key)

    input_messages = [SystemMessage(content=GENERAL_CHAT_PROMPT)] + list(state["messages"])
    response = llm.invoke(input_messages)

    return {"messages": [response]}


# ---------------------------------------------------------------------------
# Routing logic
# ---------------------------------------------------------------------------
def route_by_intent(state: TravelState) -> str:
    """Conditional edge: route to the correct specialist based on intent."""
    intent = state.get("next_agent", "general_chat")
    if intent in ("plan_trip", "planner"):
        return "planner"
    elif intent in ("search_info", "search"):
        return "search"
    elif intent == "emergency":
        return "emergency"
    else:
        return "general_chat"


# ---------------------------------------------------------------------------
# Build the graph
# ---------------------------------------------------------------------------
def build_graph() -> StateGraph:
    """Construct and compile the Himalayan Guardian agent graph.

    Flow:
        router → (plan_trip)   → planner      → END
               → (search_info) → search       → END
               → (emergency)   → emergency    → END
               → (general)     → general_chat → END
    """
    graph = StateGraph(TravelState)

    # Add nodes
    graph.add_node("router", router_node)
    graph.add_node("planner", planner_node)
    graph.add_node("search", search_node)
    graph.add_node("emergency", emergency_node)
    graph.add_node("general_chat", general_chat_node)

    # Entry point
    graph.set_entry_point("router")

    # Conditional edges from router
    graph.add_conditional_edges(
        "router",
        route_by_intent,
        {
            "planner": "planner",
            "search": "search",
            "emergency": "emergency",
            "general_chat": "general_chat",
        },
    )

    # All specialists go to END
    graph.add_edge("planner", END)
    graph.add_edge("search", END)
    graph.add_edge("emergency", END)
    graph.add_edge("general_chat", END)

    return graph.compile()


# Singleton compiled graph
_graph = None


def get_graph():
    global _graph
    if _graph is None:
        _graph = build_graph()
    return _graph
