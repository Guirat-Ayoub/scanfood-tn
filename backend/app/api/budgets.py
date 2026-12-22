
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.dependencies import get_current_user
from app.models.user import User
from app.schemas.budget import (
    BudgetCreate,
    BudgetUpdate,
    BudgetResponse,
    BudgetProgressResponse,
)
from app.services.budget import (
    create_budget,
    delete_budget,
    get_budget,
    get_user_budgets,
    update_budget,
)
from app.services.budget_analytics import get_monthly_budget_progress

router = APIRouter(
    prefix="/budgets",
    tags=["Budgets"],
)


@router.post(
    "",
    response_model=BudgetResponse,
    status_code=status.HTTP_201_CREATED,
)
def create_new_budget(
    budget_data: BudgetCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    try:
        return create_budget(
            db=db,
            budget_data=budget_data,
            user_id=current_user.id,
        )
    except ValueError as error:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail=str(error),
        )


@router.get("", response_model=list[BudgetResponse])
def read_budgets(
    year: int,
    month: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    if year < 2000 or year > 2100 or month < 1 or month > 12:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invalid budget period.",
        )

    return get_user_budgets(
        db=db,
        user_id=current_user.id,
        year=year,
        month=month,
    )


@router.get(
    "/progress",
    response_model=list[BudgetProgressResponse],
)
def read_monthly_budget_progress(
    year: int,
    month: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    if year < 2000 or year > 2100 or month < 1 or month > 12:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invalid budget period.",
        )

    return get_monthly_budget_progress(
        db=db,
        user_id=current_user.id,
        year=year,
        month=month,
    )


@router.get("/{budget_id}", response_model=BudgetResponse)
def read_budget(
    budget_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    budget = get_budget(
        db=db,
        budget_id=budget_id,
        user_id=current_user.id,
    )

    if budget is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Budget not found.",
        )

    return budget


@router.put("/{budget_id}", response_model=BudgetResponse)
def update_existing_budget(
    budget_id: int,
    budget_data: BudgetUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    budget = get_budget(
        db=db,
        budget_id=budget_id,
        user_id=current_user.id,
    )

    if budget is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Budget not found.",
        )

    return update_budget(
        db=db,
        budget=budget,
        budget_data=budget_data,
    )


@router.delete("/{budget_id}")
def delete_existing_budget(
    budget_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    budget = get_budget(
        db=db,
        budget_id=budget_id,
        user_id=current_user.id,
    )

    if budget is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Budget not found.",
        )

    delete_budget(db=db, budget=budget)

    return {"message": "Budget deleted successfully."}
