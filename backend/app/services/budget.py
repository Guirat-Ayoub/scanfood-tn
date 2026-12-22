
from sqlalchemy.orm import Session

from app.models.budget import Budget
from app.schemas.budget import BudgetCreate, BudgetUpdate


def get_user_budgets(
    db: Session,
    user_id: int,
    year: int,
    month: int,
) -> list[Budget]:
    return (
        db.query(Budget)
        .filter(
            Budget.user_id == user_id,
            Budget.year == year,
            Budget.month == month,
        )
        .order_by(Budget.category.asc())
        .all()
    )


def get_budget(
    db: Session,
    budget_id: int,
    user_id: int,
) -> Budget | None:
    return (
        db.query(Budget)
        .filter(
            Budget.id == budget_id,
            Budget.user_id == user_id,
        )
        .first()
    )


def create_budget(
    db: Session,
    budget_data: BudgetCreate,
    user_id: int,
) -> Budget:
    data = budget_data.model_dump()

    existing_budget = (
        db.query(Budget)
        .filter(
            Budget.user_id == user_id,
            Budget.year == data["year"],
            Budget.month == data["month"],
            Budget.category == data["category"],
        )
        .first()
    )

    if existing_budget:
        raise ValueError(
            "A budget already exists for this category and month."
        )

    budget = Budget(
        **data,
        user_id=user_id,
    )

    db.add(budget)
    db.commit()
    db.refresh(budget)

    return budget


def update_budget(
    db: Session,
    budget: Budget,
    budget_data: BudgetUpdate,
) -> Budget:
    update_data = budget_data.model_dump(exclude_unset=True)

    for field, value in update_data.items():
        setattr(budget, field, value)

    db.commit()
    db.refresh(budget)

    return budget


def delete_budget(db: Session, budget: Budget) -> None:
    db.delete(budget)
    db.commit()
