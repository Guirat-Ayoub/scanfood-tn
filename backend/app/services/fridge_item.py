
from sqlalchemy.orm import Session

from app.models.fridge_item import FridgeItem
from app.schemas.fridge_item import FridgeItemCreate, FridgeItemUpdate


def get_user_fridge_items(db: Session, user_id: int) -> list[FridgeItem]:
    return (
        db.query(FridgeItem)
        .filter(FridgeItem.user_id == user_id)
        .order_by(FridgeItem.expiration_date.asc().nullslast())
        .all()
    )


def get_fridge_item(
    db: Session,
    item_id: int,
    user_id: int,
) -> FridgeItem | None:
    return (
        db.query(FridgeItem)
        .filter(
            FridgeItem.id == item_id,
            FridgeItem.user_id == user_id,
        )
        .first()
    )


def create_fridge_item(
    db: Session,
    item_data: FridgeItemCreate,
    user_id: int,
) -> FridgeItem:
    fridge_item = FridgeItem(
        **item_data.model_dump(),
        user_id=user_id,
    )

    db.add(fridge_item)
    db.commit()
    db.refresh(fridge_item)

    return fridge_item


def update_fridge_item(
    db: Session,
    fridge_item: FridgeItem,
    item_data: FridgeItemUpdate,
) -> FridgeItem:
    update_data = item_data.model_dump(exclude_unset=True)

    for field, value in update_data.items():
        setattr(fridge_item, field, value)

    db.commit()
    db.refresh(fridge_item)

    return fridge_item


def delete_fridge_item(db: Session, fridge_item: FridgeItem) -> None:
    db.delete(fridge_item)
    db.commit()
