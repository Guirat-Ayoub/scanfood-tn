
from datetime import date, timedelta
from decimal import Decimal

from sqlalchemy import func
from sqlalchemy.orm import Session

from app.models.expense import Expense
from sqlalchemy import extract

def get_expense_summary(db: Session, user_id: int) -> dict:
    today = date.today()

    week_start = today - timedelta(days=today.weekday())
    month_start = today.replace(day=1)

    def get_total(start_date: date, end_date: date) -> Decimal:
        total = (
            db.query(func.coalesce(func.sum(Expense.total_amount), 0))
            .filter(
                Expense.user_id == user_id,
                Expense.purchase_date >= start_date,
                Expense.purchase_date <= end_date,
            )
            .scalar()
        )

        return Decimal(str(total))

    monthly_expenses = (
        db.query(Expense)
        .filter(
            Expense.user_id == user_id,
            Expense.purchase_date >= month_start,
            Expense.purchase_date <= today,
        )
    )

    monthly_total = get_total(month_start, today)
    purchase_count = monthly_expenses.count()

    average_purchase = (
        monthly_total / purchase_count
        if purchase_count > 0
        else Decimal("0")
    )

    return {
        "today_total": get_total(today, today),
        "week_total": get_total(week_start, today),
        "month_total": monthly_total,
        "purchase_count": purchase_count,
        "average_purchase": average_purchase.quantize(Decimal("0.001")),
    }

def get_expenses_by_category(db: Session, user_id: int) -> list[dict]:
    results = (
        db.query(
            Expense.category,
            func.sum(Expense.total_amount).label("total"),
        )
        .filter(Expense.user_id == user_id)
        .group_by(Expense.category)
        .order_by(func.sum(Expense.total_amount).desc())
        .all()
    )

    return [
        {
            "category": category,
            "total": Decimal(str(total)),
        }
        for category, total in results
    ]

def get_spending_evolution(
    db: Session,
    user_id: int,
    start_date: date,
    end_date: date,
) -> list[dict]:
    results = (
        db.query(
            Expense.purchase_date,
            func.sum(Expense.total_amount).label("total"),
        )
        .filter(
            Expense.user_id == user_id,
            Expense.purchase_date >= start_date,
            Expense.purchase_date <= end_date,
        )
        .group_by(Expense.purchase_date)
        .order_by(Expense.purchase_date.asc())
        .all()
    )

    return [
        {
            "date": purchase_date,
            "total": Decimal(str(total)),
        }
        for purchase_date, total in results
    ]

def get_monthly_spending(
    db: Session,
    user_id: int,
    months: int = 6,
) -> list[dict]:
    today = date.today()

    current_month = today.replace(day=1)

    month_index = current_month.year * 12 + current_month.month - 1
    first_month_index = month_index - months + 1

    start_year = first_month_index // 12
    start_month = first_month_index % 12 + 1

    start_date = date(start_year, start_month, 1)

    results = (
        db.query(
            extract("year", Expense.purchase_date).label("year"),
            extract("month", Expense.purchase_date).label("month"),
            func.sum(Expense.total_amount).label("total"),
        )
        .filter(
            Expense.user_id == user_id,
            Expense.purchase_date >= start_date,
            Expense.purchase_date <= today,
        )
        .group_by(
            extract("year", Expense.purchase_date),
            extract("month", Expense.purchase_date),
        )
        .order_by(
            extract("year", Expense.purchase_date),
            extract("month", Expense.purchase_date),
        )
        .all()
    )

    spending = {
        (int(year), int(month)): Decimal(str(total))
        for year, month, total in results
    }

    return [
        {
            "year": (first_month_index + i) // 12,
            "month": (first_month_index + i) % 12 + 1,
            "total": spending.get(
                (
                    (first_month_index + i) // 12,
                    (first_month_index + i) % 12 + 1,
                ),
                Decimal("0"),
            ),
        }
        for i in range(months)
    ]

def get_recent_expenses(
    db: Session,
    user_id: int,
    limit: int = 5,
) -> list[Expense]:
    return (
        db.query(Expense)
        .filter(Expense.user_id == user_id)
        .order_by(
            Expense.purchase_date.desc(),
            Expense.created_at.desc(),
        )
        .limit(limit)
        .all()
    )
def compare_monthly_spending(
    db: Session,
    user_id: int,
    year1: int,
    month1: int,
    year2: int,
    month2: int,
) -> dict:
    def get_month_total(year: int, month: int) -> Decimal:
        start_date = date(year, month, 1)

        if month == 12:
            end_date = date(year + 1, 1, 1)
        else:
            end_date = date(year, month + 1, 1)

        total = (
            db.query(func.coalesce(func.sum(Expense.total_amount), 0))
            .filter(
                Expense.user_id == user_id,
                Expense.purchase_date >= start_date,
                Expense.purchase_date < end_date,
            )
            .scalar()
        )

        return Decimal(str(total))

    total1 = get_month_total(year1, month1)
    total2 = get_month_total(year2, month2)

    difference = total2 - total1

    percentage_change = (
        (difference / total1) * 100
        if total1 > 0
        else None
    )

    return {
        "first_period": {
            "year": year1,
            "month": month1,
            "total": total1,
        },
        "second_period": {
            "year": year2,
            "month": month2,
            "total": total2,
        },
        "difference": difference,
        "percentage_change": (
            percentage_change.quantize(Decimal("0.01"))
            if percentage_change is not None
            else None
        ),
    }
def get_top_categories(
    db: Session,
    user_id: int,
    start_date: date,
    end_date: date,
    limit: int = 5,
) -> list[dict]:
    results = (
        db.query(
            Expense.category,
            func.sum(Expense.total_amount).label("total"),
        )
        .filter(
            Expense.user_id == user_id,
            Expense.purchase_date >= start_date,
            Expense.purchase_date <= end_date,
        )
        .group_by(Expense.category)
        .order_by(func.sum(Expense.total_amount).desc())
        .limit(limit)
        .all()
    )

    return [
        {
            "category": category,
            "total": Decimal(str(total)),
        }
        for category, total in results
    ]
def get_top_products(
    db: Session,
    user_id: int,
    start_date: date,
    end_date: date,
    limit: int = 5,
) -> list[dict]:
    results = (
        db.query(
            Expense.product_name,
            func.sum(Expense.quantity).label("total_quantity"),
            func.sum(Expense.total_amount).label("total_spent"),
            func.count(Expense.id).label("purchase_count"),
        )
        .filter(
            Expense.user_id == user_id,
            Expense.purchase_date >= start_date,
            Expense.purchase_date <= end_date,
        )
        .group_by(Expense.product_name)
        .order_by(func.sum(Expense.total_amount).desc())
        .limit(limit)
        .all()
    )

    return [
        {
            "product_name": product_name,
            "total_quantity": Decimal(str(total_quantity)),
            "total_spent": Decimal(str(total_spent)),
            "purchase_count": purchase_count,
        }
        for product_name, total_quantity, total_spent, purchase_count in results
    ]
def get_most_expensive_purchases(
    db: Session,
    user_id: int,
    start_date: date,
    end_date: date,
    limit: int = 5,
) -> list[dict]:
    results = (
        db.query(Expense)
        .filter(
            Expense.user_id == user_id,
            Expense.purchase_date >= start_date,
            Expense.purchase_date <= end_date,
        )
        .order_by(Expense.total_amount.desc())
        .limit(limit)
        .all()
    )

    return [
        {
            "id": expense.id,
            "product_name": expense.product_name,
            "category": expense.category,
            "quantity": expense.quantity,
            "unit": expense.unit,
            "unit_price": expense.unit_price,
            "total_amount": expense.total_amount,
            "purchase_date": expense.purchase_date,
            "source": expense.source,
        }
        for expense in results
    ]
def get_expense_history(
    db: Session,
    user_id: int,
    start_date: date,
    end_date: date,
    skip: int = 0,
    limit: int = 20,
) -> dict:
    query = db.query(Expense).filter(
        Expense.user_id == user_id,
        Expense.purchase_date >= start_date,
        Expense.purchase_date <= end_date,
    )

    total_count = query.count()

    expenses = (
        query.order_by(
            Expense.purchase_date.desc(),
            Expense.created_at.desc(),
        )
        .offset(skip)
        .limit(limit)
        .all()
    )

    total_spent = (
        db.query(func.coalesce(func.sum(Expense.total_amount), 0))
        .filter(
            Expense.user_id == user_id,
            Expense.purchase_date >= start_date,
            Expense.purchase_date <= end_date,
        )
        .scalar()
    )

    return {
        "start_date": start_date,
        "end_date": end_date,
        "total_count": total_count,
        "total_spent": Decimal(str(total_spent)),
        "expenses": expenses,
    }