"""State definitions for the itinerary planning pipeline."""

from __future__ import annotations

from typing import Annotated

from langchain_core.messages import AnyMessage
from langgraph.graph.message import add_messages
from pydantic import BaseModel, Field
from typing_extensions import TypedDict


class DayPlan(BaseModel):
    day: int
    area_id: str = ""
    area_name: str = ""
    altitude_m: int = 0
    is_rest_day: bool = False
    activity_ids: list[str] = Field(default_factory=list)
    activity_names: list[str] = Field(default_factory=list)
    daily_theme: str = ""
    estimated_cost_usd: float = 0.0
    # Filled by enricher node
    accommodation_id: str = ""
    accommodation_name: str = ""
    accommodation_cost_usd: float = 0.0
    transport_from_prev: str = ""
    transport_cost_usd: float = 0.0
    notes: str = ""


class ItineraryDraft(BaseModel):
    """Structured output schema for the drafter LLM call."""

    title: str = Field(description="Short trip title, e.g. 'Annapurna Circuit & Pokhara — 10 Days'")
    summary: str = Field(description="2-3 sentence trip summary highlighting highlights and style")
    days: list[DayPlan] = Field(description="One entry per trip day")


class PlanningState(TypedDict):
    messages: Annotated[list[AnyMessage], add_messages]

    # User profile
    user_id: str
    days: int
    budget_usd: float
    style: str       # budget | balanced | comfort | luxury
    fitness: str     # low | moderate | high
    dietary: str
    interests: list[str]
    start_location: str   # KG city/area ID

    # Working memory
    candidate_activities: list[dict]
    draft_days: list[dict]   # serialised DayPlan dicts
    title: str
    summary: str

    # Outputs
    constraint_warnings: list[str]
    permits_needed: list[dict]
    total_cost_usd: float
