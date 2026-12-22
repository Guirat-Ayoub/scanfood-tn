"""add price validation constraints

Revision ID: ce343a639517
Revises: c7fca2932e4c
Create Date: 2026-11-16 09:26:59.030177

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision: str = 'ce343a639517'
down_revision: Union[str, Sequence[str], None] = 'c7fca2932e4c'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None



def upgrade() -> None:
    op.create_check_constraint(
        "check_submission_price_positive",
        "price_submissions",
        "price > 0",
    )
    op.create_check_constraint(
        "check_submission_status",
        "price_submissions",
        "status IN ('pending', 'approved', 'rejected')",
    )
    op.create_check_constraint(
        "check_product_price_positive",
        "product_prices",
        "price > 0",
    )


def downgrade() -> None:
    op.drop_constraint(
        "check_product_price_positive",
        "product_prices",
        type_="check",
    )
    op.drop_constraint(
        "check_submission_status",
        "price_submissions",
        type_="check",
    )
    op.drop_constraint(
        "check_submission_price_positive",
        "price_submissions",
        type_="check",
    )
