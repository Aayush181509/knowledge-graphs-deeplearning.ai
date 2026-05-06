from typing import Annotated, Any
from typing_extensions import TypedDict
from langgraph.graph.message import add_messages
from langchain_core.messages import AnyMessage


class TravelState(TypedDict):
    # Conversation
    messages: Annotated[list[AnyMessage], add_messages]

    # User context
    user_id: str
    preferences: dict          # budget, style, dietary, fitness
    current_location: str      # Area or City ID
    trip_dates: dict           # start, end, days

    # Agent working memory
    intent: str                # classified intent
    kg_results: list[dict]     # structured results from Neo4j
    vector_results: list[str]  # semantic search results
    itinerary: list[dict]      # planned trip steps
    alerts: list[str]          # weather, safety, permit warnings

    # Control
    next_agent: str            # routing decision
