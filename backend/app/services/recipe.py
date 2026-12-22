
from sqlalchemy.orm import Session, joinedload

from app.models.recipe import Recipe


def get_all_recipes(db: Session) -> list[Recipe]:
    return (
        db.query(Recipe)
        .options(joinedload(Recipe.ingredients))
        .order_by(Recipe.name.asc())
        .all()
    )


def get_recipe_by_id(db: Session, recipe_id: int) -> Recipe | None:
    return (
        db.query(Recipe)
        .options(joinedload(Recipe.ingredients))
        .filter(Recipe.id == recipe_id)
        .first()
    )
