
from datetime import date, datetime, timedelta
from decimal import Decimal

from sqlalchemy.orm import Session

from app.services.expense_analytics import (
    get_expense_summary,
    get_monthly_spending,
    get_recent_expenses,
    get_top_categories,
    get_top_products,
)
from app.services.budget_analytics import get_monthly_budget_progress
from app.services.fridge_item import get_user_fridge_items
from app.services.recipe import get_all_recipes
from app.services.scan_history import get_user_scan_history


def serialize_value(value):
    if isinstance(value, datetime):
        return value.isoformat()

    if isinstance(value, date):
        return value.isoformat()

    if isinstance(value, Decimal):
        return str(value)

    if isinstance(value, dict):
        return {
            key: serialize_value(item)
            for key, item in value.items()
        }

    if isinstance(value, list):
        return [serialize_value(item) for item in value]

    return value


def build_user_context(db: Session, user_id: int) -> dict:
    today = date.today()
    month_start = today.replace(day=1)

    expense_summary = get_expense_summary(db, user_id)

    recent_expenses = get_recent_expenses(
        db=db,
        user_id=user_id,
        limit=10,
    )

    top_categories = get_top_categories(
        db=db,
        user_id=user_id,
        start_date=month_start,
        end_date=today,
        limit=10,
    )

    top_products = get_top_products(
        db=db,
        user_id=user_id,
        start_date=month_start,
        end_date=today,
        limit=5,
    )

    monthly_spending = get_monthly_spending(
        db=db,
        user_id=user_id,
        months=6,
    )

    budget_progress = get_monthly_budget_progress(
        db=db,
        user_id=user_id,
        year=today.year,
        month=today.month,
    )

    fridge_items = get_user_fridge_items(db, user_id)

    fridge_context = []

    for item in fridge_items:
        if item.expiration_date is None:
            expiration_status = "unknown"
        else:
            days_remaining = (item.expiration_date - today).days

            if days_remaining < 0:
                expiration_status = "expired"
            elif days_remaining == 0:
                expiration_status = "expires_today"
            elif days_remaining <= 3:
                expiration_status = "expiring_soon"
            else:
                expiration_status = "fresh"

        fridge_context.append({
            "name": item.name,
            "quantity": item.quantity,
            "unit": item.unit,
            "expiration_date": item.expiration_date,
            "expiration_status": expiration_status,
        })

    recipes = get_all_recipes(db)

    recipe_context = []

    for recipe in recipes:
        recipe_context.append({
            "id": recipe.id,
            "name": recipe.name,
            "description": recipe.description,
            "cuisine": recipe.cuisine,
            "difficulty": recipe.difficulty,
            "preparation_time_minutes": recipe.preparation_time_minutes,
            "cooking_time_minutes": recipe.cooking_time_minutes,
            "servings": recipe.servings,
            "instructions": recipe.instructions,
            "ingredients": [
                {
                    "name": ingredient.name,
                    "quantity": ingredient.quantity,
                    "unit": ingredient.unit,
                }
                for ingredient in recipe.ingredients
            ],
        })

    scan_history = get_user_scan_history(db, user_id)

    recent_scans = [
        {
            "product_name": product.product_name,
            "brand": product.brand,
            "barcode": product.barcode,
            "scanned_at": scan.scanned_at,
        }
        for scan, product in scan_history[:10]
    ]

    return serialize_value({
        "generated_at": datetime.now(),
        "current_date": today,
        "expenses": {
            "summary": expense_summary,
            "top_categories_this_month": top_categories,
            "top_products_this_month": top_products,
            "monthly_spending_last_six_months": monthly_spending,
            "recent_purchases": [
                {
                    "product_name": expense.product_name,
                    "category": expense.category,
                    "quantity": expense.quantity,
                    "unit": expense.unit,
                    "unit_price": expense.unit_price,
                    "total_amount": expense.total_amount,
                    "purchase_date": expense.purchase_date,
                    "source": expense.source,
                }
                for expense in recent_expenses
            ],
        },
        "budgets": {
            "current_month": budget_progress,
        },
        "fridge": {
            "items": fridge_context,
            "item_count": len(fridge_context),
        },
        "stored_recipes": recipe_context,
        "recent_scans": recent_scans,
    })
