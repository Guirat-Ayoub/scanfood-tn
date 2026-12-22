
from datetime import date, datetime
from decimal import Decimal
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field, model_validator


ExpenseCategory = Literal[
    "meat",
    "vegetables",
    "fruits",
    "dairy",
    "beverages",
    "snacks",
    "groceries",
    "other",
]

ExpenseUnit = Literal[
    "pieces",
    "kg",
    "g",
    "L",
    "ml",
    "pack",
    "other",
]


class ExpenseCreate(BaseModel):
    product_id: int | None = Field(default=None, gt=0)
    product_name: str = Field(min_length=1, max_length=255)
    category: ExpenseCategory
    quantity: Decimal = Field(gt=0, max_digits=10, decimal_places=3)
    unit: ExpenseUnit
    unit_price: Decimal = Field(ge=0, max_digits=10, decimal_places=3)
    purchase_date: date = Field(default_factory=date.today)
    source: Literal["manual", "scan"] = "manual"

    @model_validator(mode="after")
    def calculate_total_limit(self):
        total = self.quantity * self.unit_price

        if total > Decimal("9999999.999"):
            raise ValueError("Total amount exceeds the allowed limit.")

        return self


class ExpenseUpdate(BaseModel):
    product_name: str | None = Field(default=None, min_length=1, max_length=255)
    category: ExpenseCategory | None = None
    quantity: Decimal | None = Field(default=None, gt=0, max_digits=10, decimal_places=3)
    unit: ExpenseUnit | None = None
    unit_price: Decimal | None = Field(default=None, ge=0, max_digits=10, decimal_places=3)
    purchase_date: date | None = None

    @model_validator(mode="after")
    def validate_non_null_fields(self):
        for field, value in self.model_dump(exclude_unset=True).items():
            if value is None:
                raise ValueError(f"{field} cannot be null.")
        return self


class ExpenseResponse(BaseModel):
    id: int
    user_id: int
    product_id: int | None
    product_name: str
    category: str
    quantity: Decimal
    unit: str
    unit_price: Decimal
    total_amount: Decimal
    purchase_date: date
    source: str
    created_at: datetime

    model_config = ConfigDict(from_attributes=True)
