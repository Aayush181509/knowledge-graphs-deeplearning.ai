from pydantic import BaseModel, Field


class TripPlanRequest(BaseModel):
    user_id: str = Field(default="anonymous")
    days: int = Field(ge=1, le=30)
    budget_usd: float = Field(ge=0)
    style: str = Field(default="balanced")   # budget | balanced | comfort | luxury
    dietary: str = Field(default="")
    fitness: str = Field(default="moderate") # low | moderate | high
    interests: list[str] = Field(default_factory=list)
    start_location: str = Field(default="CT-KTM")  # KG city/area ID; default = Kathmandu


class TripDay(BaseModel):
    day: int
    area_id: str = ""
    location: str = ""          # human-readable area name
    altitude_m: int = 0
    is_rest_day: bool = False
    activity_ids: list[str] = Field(default_factory=list)
    activities: list[str] = Field(default_factory=list)   # human-readable names
    daily_theme: str = ""
    accommodation: str = ""
    accommodation_cost_usd: float = 0.0
    transport_from_prev: str = ""
    transport_cost_usd: float = 0.0
    meals: list[str] = Field(default_factory=list)
    notes: str = ""
    estimated_cost_usd: float = 0.0


class TripPlanResponse(BaseModel):
    trip_id: int | None = None
    user_id: str = ""
    title: str
    summary: str
    days: int
    total_cost_usd: float
    permits_needed: list[dict] = Field(default_factory=list)
    itinerary: list[TripDay] = Field(default_factory=list)
    alerts: list[str] = Field(default_factory=list)
