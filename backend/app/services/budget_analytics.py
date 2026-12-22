
import calendar
from datetime import date
from decimal import Decimal, ROUND_HALF_UP

from sqlalchemy import func
from sqlalchemy.orm import Session

from app.models.budget import Budget
from app.models.expense import Expense


def get_budget_progress(
    db: Session,
    budget: Budget,
    user_id: int,
) -> dict:
    start_date = date(budget.year, budget.month, 1)
    last_day = calendar.monthrange(budget.year, budget.month)[1]
    end_date = date(budget.year, budget.month, last_day)

    query = db.query(
        func.coalesce(func.sum(Expense.total_amount), 0)
    ).filter(
        Expense.user_id == user_id,
        Expense.purchase_date >= start_date,
        Expense.purchase_date <= end_date,
    )

    if budget.category != "overall":
        query = query.filter(
            Expense.category == budget.category
        )

    spent = Decimal(str(query.scalar()))

    remaining = budget.amount - spent

    percentage = (
        (spent / budget.amount) * Decimal("100")
    ).quantize(
        Decimal("0.01"),
        rounding=ROUND_HALF_UP,
    )

    if percentage >= Decimal("100"):
        alert_level = "exceeded"
    elif percentage >= Decimal("90"):
        alert_level = "critical"
    elif percentage >= Decimal("75"):
        alert_level = "warning"
    else:
        alert_level = "normal"

    return {
        "budget_id": budget.id,
        "year": budget.year,
        "month": budget.month,
        "category": budget.category,
        "budget_amount": budget.amount,
        "spent_amount": spent,
        "remaining_amount": remaining,
        "usage_percentage": percentage,
        "alert_level": alert_level,
    }


def get_monthly_budget_progress(
    db: Session,
    user_id: int,
    year: int,
    month: int,
) -> list[dict]:
    budgets = (
        db.query(Budget)
        .filter(
            Budget.user_id == user_id,
            Budget.year == year,
            Budget.month == month,
        )
        .order_by(Budget.category.asc())
        .all()
    )

    return [
        get_budget_progress(
            db=db,
            budget=budget,
            user_id=user_id,
        )
        for budget in budgets
    ]
