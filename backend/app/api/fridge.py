
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.dependencies import get_current_user
from app.models.user import User
from app.schemas.fridge_item import (
    FridgeItemCreate,
    FridgeItemUpdate,
    FridgeItemResponse,
)
from app.services.fridge_item import (
    get_user_fridge_items,
    get_fridge_item,
    create_fridge_item,
    update_fridge_item,
    delete_fridge_item,
)

router = APIRouter(
    prefix="/fridge",
    tags=["Smart Fridge"],
)


@router.get("/", response_model=list[FridgeItemResponse])
def read_fridge_items(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    return get_user_fridge_items(
        db=db,
        user_id=current_user.id,
    )


@router.post(
    "/",
    response_model=FridgeItemResponse,
    status_code=status.HTTP_201_CREATED,
)
def add_fridge_item(
    item_data: FridgeItemCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    return create_fridge_item(
        db=db,
        item_data=item_data,
        user_id=current_user.id,
    )


@router.get("/{item_id}", response_model=FridgeItemResponse)
def read_fridge_item(
    item_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    item = get_fridge_item(
        db=db,
        item_id=item_id,
        user_id=current_user.id,
    )

    if item is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Fridge item not found.",
        )

    return item


@router.put("/{item_id}", response_model=FridgeItemResponse)
def edit_fridge_item(
    item_id: int,
    item_data: FridgeItemUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    item = get_fridge_item(
        db=db,
        item_id=item_id,
        user_id=current_user.id,
    )

    if item is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Fridge item not found.",
        )

    return update_fridge_item(
        db=db,
        fridge_item=item,
        item_data=item_data,
    )


@router.delete("/{item_id}")
def remove_fridge_item(
    item_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    item = get_fridge_item(
        db=db,
        item_id=item_id,
        user_id=current_user.id,
    )

    if item is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Fridge item not found.",
        )

    delete_fridge_item(
        db=db,
        fridge_item=item,
    )

    return {
        "message": "Fridge item deleted successfully.",
    }
