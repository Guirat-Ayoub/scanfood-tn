
from decimal import Decimal, ROUND_HALF_UP

from sqlalchemy.orm import Session

from app.models.expense import Expense
from app.schemas.expense import ExpenseCreate, ExpenseUpdate


def calculate_total(quantity: Decimal, unit_price: Decimal) -> Decimal:
    return (quantity * unit_price).quantize(
        Decimal("0.001"),
        rounding=ROUND_HALF_UP,
    )


def get_user_expenses(db: Session, user_id: int) -> list[Expense]:
    return (
        db.query(Expense)
        .filter(Expense.user_id == user_id)
        .order_by(
            Expense.purchase_date.desc(),
            Expense.created_at.desc(),
        )
        .all()
    )


def get_expense(
    db: Session,
    expense_id: int,
    user_id: int,
) -> Expense | None:
    return (
        db.query(Expense)
        .filter(
            Expense.id == expense_id,
            Expense.user_id == user_id,
        )
        .first()
    )


def create_expense(
    db: Session,
    expense_data: ExpenseCreate,
    user_id: int,
) -> Expense:
    data = expense_data.model_dump()

    total_amount = calculate_total(
        data["quantity"],
        data["unit_price"],
    )

    if total_amount > Decimal("9999999.999"):
        raise ValueError("Total amount exceeds the allowed limit.")

    expense = Expense(
        **data,
        total_amount=total_amount,
        user_id=user_id,
    )

    db.add(expense)
    db.commit()
    db.refresh(expense)

    return expense


def update_expense(
    db: Session,
    expense: Expense,
    expense_data: ExpenseUpdate,
) -> Expense:
    update_data = expense_data.model_dump(exclude_unset=True)

    quantity = update_data.get("quantity", expense.quantity)
    unit_price = update_data.get("unit_price", expense.unit_price)

    total_amount = calculate_total(quantity, unit_price)

    if total_amount > Decimal("9999999.999"):
        raise ValueError("Total amount exceeds the allowed limit.")

    for field, value in update_data.items():
        setattr(expense, field, value)

    expense.total_amount = total_amount

    db.commit()
    db.refresh(expense)

    return expense


def delete_expense(db: Session, expense: Expense) -> None:
    db.delete(expense)
    db.commit()
