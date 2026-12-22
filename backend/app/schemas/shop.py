
from pydantic import BaseModel, Field


class ShopCreate(BaseModel):
    name: str = Field(min_length=2, max_length=255)
    address: str | None = None
    city: str | None = None
    latitude: float | None = Field(default=None, ge=-90, le=90)
    longitude: float | None = Field(default=None, ge=-180, le=180)


class ShopResponse(BaseModel):
    id: int
    name: str
    address: str | None = None
    city: str | None = None
    latitude: float | None = None
    longitude: float | None = None

    model_config = {"from_attributes": True}
