"""Router Agent — classifies user intent and routes to specialist agents."""

from __future__ import annotations

from langchain_openai import ChatOpenAI
from langchain_core.messages import SystemMessage, HumanMessage

from app.config import get_settings
from app.agents.state import TravelState

ROUTER_SYSTEM_PROMPT = """\
You are the routing agent for the Himalayan Guardian Nepal travel assistant.
Your ONLY job is to classify the user's intent and decide which specialist agent
should handle the request.

Classify into exactly ONE of these intents:
- plan_trip: User wants to plan a trip, trek, tour, itinerary, or asks about routes/schedules/budgets.
- search_info: User is looking for information about places, restaurants, hotels, activities, culture, or general travel knowledge.
- emergency: User reports a medical emergency, altitude sickness, injury, theft, lost documents, or needs urgent help.
- general_chat: Casual conversation, greetings, thanks, or questions unrelated to Nepal travel.

Respond with ONLY the intent label, nothing else. Examples:
  "Plan a 10-day trek" → plan_trip
  "Best restaurants near Thamel" → search_info
  "I have altitude sickness at Gorak Shep" → emergency
  "Hello, how are you?" → general_chat
  "What permits do I need for EBC?" → search_info
  "Create an itinerary for Pokhara and Chitwan" → plan_trip
  "I fell and broke my leg on the trail" → emergency
"""

VALID_INTENTS = {"plan_trip", "search_info", "emergency", "general_chat"}


def router_node(state: TravelState) -> dict:
    """Classify intent from the latest user message and set next_agent."""
    s = get_settings()
    llm = ChatOpenAI(model=s.openai_model, temperature=0, api_key=s.openai_api_key)

    # Get the last user message
    last_msg = ""
    for m in reversed(state["messages"]):
        if hasattr(m, "type") and m.type == "human":
            last_msg = m.content
            break
        elif hasattr(m, "role") and m.role == "user":
            last_msg = m.content
            break

    if not last_msg:
        return {"intent": "general_chat", "next_agent": "general_chat"}

    response = llm.invoke([
        SystemMessage(content=ROUTER_SYSTEM_PROMPT),
        HumanMessage(content=last_msg),
    ])

    intent = response.content.strip().lower().replace(" ", "_")
    if intent not in VALID_INTENTS:
        intent = "general_chat"

    return {"intent": intent, "next_agent": intent}
