
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.dependencies import get_current_admin
from app.models.product import Product
from app.models.product_price import ProductPrice
from app.models.shop import Shop
from app.models.user import User
from app.schemas.price import (
    PriceComparisonItem,
    PriceCreate,
    PriceSubmissionCreate,
    PriceSubmissionResponse,
    PriceSubmissionReview,
)
from app.schemas.shop import ShopCreate, ShopResponse
from app.services.price_comparison import get_product_price_comparison
from app.services.price_submission import (
    get_pending_submissions,
    review_price_submission,
    submit_product_price,
)


router = APIRouter(
    prefix="/shops",
    tags=["Shops"],
)


@router.post("/", response_model=ShopResponse, status_code=201)
def create_shop(shop_data: ShopCreate, db: Session = Depends(get_db)):
    existing_shop = db.query(Shop).filter(
        Shop.name == shop_data.name,
        Shop.address == shop_data.address,
    ).first()

    if existing_shop:
        raise HTTPException(
            status_code=409,
            detail="This shop already exists.",
        )

    new_shop = Shop(**shop_data.model_dump())

    db.add(new_shop)
    db.commit()
    db.refresh(new_shop)

    return new_shop


@router.get("/", response_model=list[ShopResponse])
def get_shops(db: Session = Depends(get_db)):
    shops = db.query(Shop).order_by(Shop.id.asc()).all()
    return shops


@router.get(
    "/compare/{barcode}",
    response_model=list[PriceComparisonItem],
)
def compare_product_prices(
    barcode: str,
    db: Session = Depends(get_db),
):
    if not barcode.isdigit():
        raise HTTPException(
            status_code=400,
            detail="Invalid barcode. Only digits are allowed.",
        )

    results = get_product_price_comparison(barcode, db)

    if results is None:
        raise HTTPException(
            status_code=404,
            detail="Product not found.",
        )

    return results


@router.post("/{shop_id}/prices/{barcode}", status_code=201)
def add_product_price(
    shop_id: int,
    barcode: str,
    price_data: PriceCreate,
    db: Session = Depends(get_db),
    current_admin: User = Depends(get_current_admin),
):
    if not barcode.isdigit():
        raise HTTPException(
            status_code=400,
            detail="Invalid barcode. Only digits are allowed.",
        )

    shop = db.query(Shop).filter(Shop.id == shop_id).first()

    if shop is None:
        raise HTTPException(
            status_code=404,
            detail="Shop not found.",
        )

    product = db.query(Product).filter(
        Product.barcode == barcode
    ).first()

    if product is None:
        raise HTTPException(
            status_code=404,
            detail="Product not found.",
        )

    new_price = ProductPrice(
        product_id=product.id,
        shop_id=shop.id,
        price=price_data.price,
        currency=price_data.currency.upper(),
    )

    db.add(new_price)
    db.commit()
    db.refresh(new_price)

    return {
        "message": "Product price added successfully.",
        "shop_id": shop.id,
        "product_barcode": product.barcode,
        "price": new_price.price,
        "currency": new_price.currency,
        "recorded_at": new_price.recorded_at,
    }


@router.post("/{shop_id}/prices/{barcode}/submit", status_code=201)
def submit_price(
    shop_id: int,
    barcode: str,
    submission_data: PriceSubmissionCreate,
    db: Session = Depends(get_db),
):
    if not barcode.isdigit():
        raise HTTPException(
            status_code=400,
            detail="Invalid barcode. Only digits are allowed.",
        )

    submission, error = submit_product_price(
        barcode=barcode,
        shop_id=shop_id,
        price=submission_data.price,
        currency=submission_data.currency,
        db=db,
    )

    if error == "product":
        raise HTTPException(
            status_code=404,
            detail="Product not found.",
        )

    if error == "shop":
        raise HTTPException(
            status_code=404,
            detail="Shop not found.",
        )

    return {
        "message": "Price submitted successfully. Waiting for approval.",
        "submission_id": submission.id,
        "shop_id": submission.shop_id,
        "product_barcode": barcode,
        "price": submission.price,
        "currency": submission.currency,
        "status": submission.status,
        "submitted_at": submission.submitted_at,
    }


@router.patch("/submissions/{submission_id}/review")
def review_submission(
    submission_id: int,
    review_data: PriceSubmissionReview,
    db: Session = Depends(get_db),
    current_admin: User = Depends(get_current_admin),
):
    submission, error = review_price_submission(
        submission_id=submission_id,
        decision=review_data.decision,
        db=db,
    )

    if error == "not_found":
        raise HTTPException(
            status_code=404,
            detail="Price submission not found.",
        )

    if error == "already_reviewed":
        raise HTTPException(
            status_code=409,
            detail="This submission has already been reviewed.",
        )

    return {
        "message": f"Price submission {submission.status}.",
        "submission_id": submission.id,
        "status": submission.status,
    }


@router.get(
    "/submissions/pending",
    response_model=list[PriceSubmissionResponse],
)
def get_pending_price_submissions(
    db: Session = Depends(get_db),
    current_admin: User = Depends(get_current_admin),
):
    return get_pending_submissions(db)
