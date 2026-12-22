
from datetime import datetime
from decimal import Decimal
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field


BudgetCategory = Literal[
    "overall",
    "meat",
    "vegetables",
    "fruits",
    "dairy",
    "beverages",
    "snacks",
    "groceries",
    "other",
]


class BudgetCreate(BaseModel):
    year: int = Field(ge=2000, le=2100)
    month: int = Field(ge=1, le=12)
    category: BudgetCategory = "overall"
    amount: Decimal = Field(gt=0, max_digits=10, decimal_places=3)


class BudgetUpdate(BaseModel):
    amount: Decimal = Field(gt=0, max_digits=10, decimal_places=3)


class BudgetResponse(BaseModel):
    id: int
    user_id: int
    year: int
    month: int
    category: str
    amount: Decimal
    created_at: datetime
    updated_at: datetime

    model_config = ConfigDict(from_attributes=True)


class BudgetProgressResponse(BaseModel):
    budget_id: int
    year: int
    month: int
    category: str
    budget_amount: Decimal
    spent_amount: Decimal
    remaining_amount: Decimal
    usage_percentage: Decimal
    alert_level: Literal[
        "normal",
        "warning",
        "critical",
        "exceeded",
    ]
