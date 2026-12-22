
from pydantic import BaseModel, Field


class ProductResponse(BaseModel):
    barcode: str
    product_name: str | None = None
    brands: str | None = None
    quantity: str | None = None
    image_url: str | None = None
    ingredients_text: str | None = None
    nutriscore_grade: str | None = None

    categories: list[str] = Field(default_factory=list)
    allergens: list[str] = Field(default_factory=list)

    energy_kcal_100g: float | None = None
    fat_100g: float | None = None
    saturated_fat_100g: float | None = None
    carbohydrates_100g: float | None = None
    sugars_100g: float | None = None
    fiber_100g: float | None = None
    proteins_100g: float | None = None
    salt_100g: float | None = None

    energy_kcal_100ml: float | None = None
    fat_100ml: float | None = None
    saturated_fat_100ml: float | None = None
    carbohydrates_100ml: float | None = None
    sugars_100ml: float | None = None
    fiber_100ml: float | None = None
    proteins_100ml: float | None = None
    salt_100ml: float | None = None
    nutrition_data_per: str | None = None
    
    nutrition_score: float | None = None
    nutrition_penalties: dict[str, float] = Field(default_factory=dict)
    nutrition_bonuses: dict[str, float] = Field(default_factory=dict)
    nutrition_explanations: list[str] = Field(default_factory=list)
    nutrition_missing_data: list[str] = Field(default_factory=list)
    nutrition_is_reliable: bool = False
