
from sqlalchemy.orm import Session

from app.models.product import Product
from app.models.scan_history import ScanHistory


def create_scan_history(
    db: Session,
    user_id: int,
    barcode: str,
) -> ScanHistory:
    product = db.query(Product).filter(
        Product.barcode == barcode
    ).first()

    if product is None:
        raise ValueError("Product not found.")

    scan = ScanHistory(
        user_id=user_id,
        product_id=product.id,
    )

    db.add(scan)
    db.commit()
    db.refresh(scan)

    return scan


def get_user_scan_history(
    db: Session,
    user_id: int,
) -> list[tuple[ScanHistory, Product]]:
    return (
        db.query(ScanHistory, Product)
        .join(Product, ScanHistory.product_id == Product.id)
        .filter(ScanHistory.user_id == user_id)
        .order_by(ScanHistory.scanned_at.desc())
        .all()
    )


def clear_user_scan_history(
    db: Session,
    user_id: int,
) -> int:
    deleted_count = (
        db.query(ScanHistory)
        .filter(ScanHistory.user_id == user_id)
        .delete(synchronize_session=False)
    )

    db.commit()

    return deleted_count
