
from datetime import datetime

from pydantic import BaseModel, ConfigDict, Field


class AIMessageCreate(BaseModel):
    content: str = Field(min_length=1, max_length=10000)


class AIMessageResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    role: str
    content: str
    created_at: datetime


class AIConversationCreate(BaseModel):
    title: str = Field(default="New conversation", min_length=1, max_length=255)


class AIConversationResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    title: str
    created_at: datetime
    updated_at: datetime


class AIConversationDetailResponse(AIConversationResponse):
    messages: list[AIMessageResponse]


class AIChatRequest(BaseModel):
    conversation_id: int | None = None
    message: str = Field(min_length=1, max_length=10000)


class AIChatResponse(BaseModel):
    conversation_id: int
    message: AIMessageResponse
