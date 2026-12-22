
from sqlalchemy.orm import Session

from app.models.price_submission import PriceSubmission
from app.models.product import Product
from app.models.shop import Shop
from app.models.product_price import ProductPrice

def submit_product_price(
    barcode: str,
    shop_id: int,
    price: float,
    currency: str,
    db: Session,
):
    product = db.query(Product).filter(
        Product.barcode == barcode
    ).first()

    if product is None:
        return None, "product"

    shop = db.query(Shop).filter(
        Shop.id == shop_id
    ).first()

    if shop is None:
        return None, "shop"

    submission = PriceSubmission(
        product_id=product.id,
        shop_id=shop.id,
        price=price,
        currency=currency.upper(),
        status="pending",
    )

    db.add(submission)
    db.commit()
    db.refresh(submission)

    return submission, None

def review_price_submission(
    submission_id: int,
    decision: str,
    db: Session,
):
    submission = db.query(PriceSubmission).filter(
        PriceSubmission.id == submission_id
    ).first()

    if submission is None:
        return None, "not_found"

    if submission.status != "pending":
        return None, "already_reviewed"

    if decision == "approved":
        verified_price = ProductPrice(
            product_id=submission.product_id,
            shop_id=submission.shop_id,
            price=submission.price,
            currency=submission.currency,
        )
        db.add(verified_price)

    submission.status = decision

    db.commit()
    db.refresh(submission)

    return submission, None

def get_pending_submissions(db: Session):
    return (
        db.query(PriceSubmission)
        .filter(PriceSubmission.status == "pending")
        .order_by(PriceSubmission.submitted_at.asc())
        .all()
    )
