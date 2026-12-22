
from datetime import date, datetime

from pydantic import BaseModel, ConfigDict, Field


class FridgeItemCreate(BaseModel):
    name: str = Field(min_length=1, max_length=255)
    quantity: float = Field(gt=0)
    unit: str = Field(min_length=1, max_length=50)
    expiration_date: date | None = None


class FridgeItemUpdate(BaseModel):
    name: str | None = Field(default=None, min_length=1, max_length=255)
    quantity: float | None = Field(default=None, gt=0)
    unit: str | None = Field(default=None, min_length=1, max_length=50)
    expiration_date: date | None = None


class FridgeItemResponse(BaseModel):
    id: int
    user_id: int
    name: str
    quantity: float
    unit: str
    expiration_date: date | None = None
    created_at: datetime

    model_config = ConfigDict(from_attributes=True)
