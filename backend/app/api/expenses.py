
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.dependencies import get_current_user
from app.models.product import Product
from app.models.user import User
from app.schemas.expense import ExpenseCreate, ExpenseUpdate, ExpenseResponse
from app.services.expense import (
    create_expense,
    delete_expense,
    get_expense,
    get_user_expenses,
    update_expense,
)
from app.services.expense_analytics import get_expense_summary
from app.services.expense_analytics import (
    get_expense_summary,
    get_expenses_by_category,
)
from datetime import date
from fastapi import Query
from app.services.expense_analytics import (
    get_expense_summary,
    get_expenses_by_category,
    get_spending_evolution,
)
from app.services.expense_analytics import (
    get_expense_summary,
    get_expenses_by_category,
    get_spending_evolution,
    get_monthly_spending,
)
from app.services.expense_analytics import (
    get_expense_summary,
    get_expenses_by_category,
    get_spending_evolution,
    get_monthly_spending,
    get_recent_expenses,
)
from app.services.expense_analytics import (
    get_expense_summary,
    get_expenses_by_category,
    get_spending_evolution,
    get_monthly_spending,
    get_recent_expenses,
    compare_monthly_spending,
    get_top_categories,
    get_top_products,
    get_most_expensive_purchases,
    get_expense_history,
)
router = APIRouter(
    prefix="/expenses",
    tags=["Expenses"],
)


@router.post("", response_model=ExpenseResponse, status_code=status.HTTP_201_CREATED)
def create_new_expense(
    expense_data: ExpenseCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    if expense_data.product_id is not None:
        product = db.query(Product).filter(
            Product.id == expense_data.product_id
        ).first()

        if product is None:
            raise HTTPException(
                status_code=404,
                detail="Product not found.",
            )

    return create_expense(
        db=db,
        expense_data=expense_data,
        user_id=current_user.id,
    )


@router.get("", response_model=list[ExpenseResponse])
def read_expenses(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    return get_user_expenses(
        db=db,
        user_id=current_user.id,
    )

@router.get("/analytics/summary")
def read_expense_summary(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    return get_expense_summary(
        db=db,
        user_id=current_user.id,
    )
@router.get("/analytics/categories")
def read_expenses_by_category(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    return get_expenses_by_category(
        db=db,
        user_id=current_user.id,
    )
@router.get("/analytics/evolution")
def read_spending_evolution(
    start_date: date = Query(...),
    end_date: date = Query(...),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    if start_date > end_date:
        raise HTTPException(
            status_code=400,
            detail="Start date must be before or equal to end date.",
        )

    return get_spending_evolution(
        db=db,
        user_id=current_user.id,
        start_date=start_date,
        end_date=end_date,
    )
@router.get("/analytics/monthly")
def read_monthly_spending(
    months: int = Query(6, ge=1, le=24),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    return get_monthly_spending(
        db=db,
        user_id=current_user.id,
        months=months,
    )
@router.get("/analytics/recent")
def read_recent_expenses(
    limit: int = Query(5, ge=1, le=50),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    return get_recent_expenses(
        db=db,
        user_id=current_user.id,
        limit=limit,
    )
@router.get("/{expense_id}", response_model=ExpenseResponse)
def read_expense(
    expense_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    expense = get_expense(
        db=db,
        expense_id=expense_id,
        user_id=current_user.id,
    )

    if expense is None:
        raise HTTPException(
            status_code=404,
            detail="Expense not found.",
        )

    return expense


@router.put("/{expense_id}", response_model=ExpenseResponse)
def update_existing_expense(
    expense_id: int,
    expense_data: ExpenseUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    expense = get_expense(
        db=db,
        expense_id=expense_id,
        user_id=current_user.id,
    )

    if expense is None:
        raise HTTPException(
            status_code=404,
            detail="Expense not found.",
        )

    return update_expense(
        db=db,
        expense=expense,
        expense_data=expense_data,
    )


@router.delete("/{expense_id}")
def delete_existing_expense(
    expense_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    expense = get_expense(
        db=db,
        expense_id=expense_id,
        user_id=current_user.id,
    )

    if expense is None:
        raise HTTPException(
            status_code=404,
            detail="Expense not found.",
        )

    delete_expense(db=db, expense=expense)

    return {"message": "Expense deleted successfully."}
@router.get("/analytics/top-categories")
def read_top_categories(
    start_date: date = Query(...),
    end_date: date = Query(...),
    limit: int = Query(5, ge=1, le=20),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    if start_date > end_date:
        raise HTTPException(
            status_code=400,
            detail="Start date must be before or equal to end date.",
        )

    return get_top_categories(
        db=db,
        user_id=current_user.id,
        start_date=start_date,
        end_date=end_date,
        limit=limit,
    )
@router.get("/analytics/top-products")
def read_top_products(
    start_date: date = Query(...),
    end_date: date = Query(...),
    limit: int = Query(5, ge=1, le=20),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    if start_date > end_date:
        raise HTTPException(
            status_code=400,
            detail="Start date must be before or equal to end date.",
        )

    return get_top_products(
        db=db,
        user_id=current_user.id,
        start_date=start_date,
        end_date=end_date,
        limit=limit,
    )
@router.get("/analytics/most-expensive")
def read_most_expensive_purchases(
    start_date: date = Query(...),
    end_date: date = Query(...),
    limit: int = Query(5, ge=1, le=20),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    if start_date > end_date:
        raise HTTPException(
            status_code=400,
            detail="Start date must be before or equal to end date.",
        )

    return get_most_expensive_purchases(
        db=db,
        user_id=current_user.id,
        start_date=start_date,
        end_date=end_date,
        limit=limit,
    )
@router.get("/analytics/history")
def read_expense_history(
    start_date: date = Query(...),
    end_date: date = Query(...),
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    if start_date > end_date:
        raise HTTPException(
            status_code=400,
            detail="Start date must be before or equal to end date.",
        )

    return get_expense_history(
        db=db,
        user_id=current_user.id,
        start_date=start_date,
        end_date=end_date,
        skip=skip,
        limit=limit,
    )
@router.get("/analytics/compare")
def read_monthly_comparison(
    year1: int = Query(..., ge=2000, le=2100),
    month1: int = Query(..., ge=1, le=12),
    year2: int = Query(..., ge=2000, le=2100),
    month2: int = Query(..., ge=1, le=12),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    return compare_monthly_spending(
        db=db,
        user_id=current_user.id,
        year1=year1,
        month1=month1,
        year2=year2,
        month2=month2,
    )
