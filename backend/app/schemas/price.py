
from datetime import datetime
from decimal import Decimal

from pydantic import BaseModel, Field
from typing import Literal

class PriceCreate(BaseModel):
    price: Decimal = Field(gt=0, max_digits=10, decimal_places=3)
    currency: str = Field(default="TND", min_length=3, max_length=3)


class PriceComparisonItem(BaseModel):
    shop_id: int
    shop_name: str
    address: str | None = None
    city: str | None = None
    price: Decimal
    currency: str
    recorded_at: datetime
class PriceSubmissionCreate(BaseModel):
    price: Decimal = Field(gt=0, max_digits=10, decimal_places=3)
    currency: str = Field(default="TND", min_length=3, max_length=3)

class PriceSubmissionResponse(BaseModel):
    id: int
    product_id: int
    shop_id: int
    price: Decimal
    currency: str
    status: str
    submitted_at: datetime

    model_config = {"from_attributes": True}

class PriceSubmissionReview(BaseModel):
    decision: Literal["approved", "rejected"]
