
from sqlalchemy.orm import Session

from app.models.product import Product
from app.models.product_price import ProductPrice
from app.models.shop import Shop


def get_product_price_comparison(barcode: str, db: Session):
    product = db.query(Product).filter(
        Product.barcode == barcode
    ).first()

    if product is None:
        return None

    results = (
        db.query(ProductPrice, Shop)
        .join(Shop, ProductPrice.shop_id == Shop.id)
        .filter(ProductPrice.product_id == product.id)
        .order_by(ProductPrice.price.asc())
        .all()
    )

    return [
        {
            "shop_id": shop.id,
            "shop_name": shop.name,
            "address": shop.address,
            "city": shop.city,
            "price": price.price,
            "currency": price.currency,
            "recorded_at": price.recorded_at,
        }
        for price, shop in results
    ]
