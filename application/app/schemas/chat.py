from pydantic import BaseModel, Field


class ChatRequest(BaseModel):
    user_id: str = Field(default="anonymous")
    message: str
    preferences: dict = Field(default_factory=dict)
    current_location: str = ""


class ChatMessage(BaseModel):
    role: str
    content: str


class ChatResponse(BaseModel):
    user_id: str
    message: ChatMessage
    sources: list[dict] = Field(default_factory=list)
