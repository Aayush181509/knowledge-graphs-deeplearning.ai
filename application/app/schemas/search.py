from pydantic import BaseModel, Field


class SearchRequest(BaseModel):
    query: str
    collection: str = Field(default="places")
    top_k: int = Field(default=5, ge=1, le=20)


class SearchResult(BaseModel):
    id: str
    text: str
    metadata: dict = Field(default_factory=dict)
    score: float | None = None


class SearchResponse(BaseModel):
    query: str
    results: list[SearchResult] = Field(default_factory=list)
    total: int = 0
