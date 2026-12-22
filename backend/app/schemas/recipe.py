
from pydantic import BaseModel, ConfigDict
from pydantic import BaseModel, ConfigDict, Field

class RecipeIngredientResponse(BaseModel):
    id: int
    name: str
    quantity: str | None = None
    unit: str | None = None

    model_config = ConfigDict(from_attributes=True)


class RecipeResponse(BaseModel):
    id: int
    name: str
    description: str | None = None
    cuisine: str
    difficulty: str
    preparation_time_minutes: int
    cooking_time_minutes: int
    servings: int
    image_url: str | None = None
    instructions: str
    ingredients: list[RecipeIngredientResponse] = Field(default_factory=list)

    model_config = ConfigDict(from_attributes=True)
