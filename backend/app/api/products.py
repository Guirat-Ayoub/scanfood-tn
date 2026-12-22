
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.models.product import Product
from app.schemas.product import ProductResponse
from app.services.open_food_facts import get_product_by_barcode
from app.services.product_mapper import map_product


router = APIRouter(
    prefix="/products",
    tags=["Products"],
)


@router.get("/{barcode}", response_model=ProductResponse)
async def get_product(barcode: str, db: Session = Depends(get_db)):
    if not barcode.isdigit():
        raise HTTPException(
            status_code=400,
            detail="Invalid barcode. Only digits are allowed.",
        )

    try:
        product = await get_product_by_barcode(barcode)

    except Exception:
        raise HTTPException(
            status_code=502,
            detail="Unable to retrieve product information.",
        )

    if product is None:
        raise HTTPException(
            status_code=404,
            detail="Product not found.",
        )

    product_data = map_product(barcode, product)

    db_product = db.query(Product).filter(
        Product.barcode == barcode
    ).first()

    if db_product is None:
        db_product = Product(
            barcode=barcode,
            product_name=product_data.product_name,
            brand=product_data.brands,
            image_url=product_data.image_url,
        )
        db.add(db_product)
    else:
        db_product.product_name = product_data.product_name
        db_product.brand = product_data.brands
        db_product.image_url = product_data.image_url

    db.commit()

    return product_data
