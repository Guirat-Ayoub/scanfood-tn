
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.dependencies import get_current_user
from app.models.product import Product
from app.models.user import User
from app.schemas.scan_history import ScanHistoryResponse
from app.services.scan_history import (
    create_scan_history,
    get_user_scan_history,
    clear_user_scan_history,
)

router = APIRouter(
    prefix="/scan-history",
    tags=["Scan History"],
)


@router.post("/{barcode}", response_model=ScanHistoryResponse)
def record_scan(
    barcode: str,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    if not barcode.isdigit():
        raise HTTPException(
            status_code=400,
            detail="Invalid barcode. Only digits are allowed.",
        )

    try:
        scan = create_scan_history(
            db=db,
            user_id=current_user.id,
            barcode=barcode,
        )
    except ValueError:
        raise HTTPException(
            status_code=404,
            detail="Product not found. Retrieve the product before recording the scan.",
        )

    product = db.query(Product).filter(
        Product.id == scan.product_id
    ).first()

    return ScanHistoryResponse(
        id=scan.id,
        product_id=product.id,
        barcode=product.barcode,
        product_name=product.product_name,
        brand=product.brand,
        image_url=product.image_url,
        scanned_at=scan.scanned_at,
    )


@router.get("", response_model=list[ScanHistoryResponse])
def read_scan_history(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    history = get_user_scan_history(
        db=db,
        user_id=current_user.id,
    )

    return [
        ScanHistoryResponse(
            id=scan.id,
            product_id=product.id,
            barcode=product.barcode,
            product_name=product.product_name,
            brand=product.brand,
            image_url=product.image_url,
            scanned_at=scan.scanned_at,
        )
        for scan, product in history
    ]


@router.delete("")
def delete_scan_history(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    deleted_count = clear_user_scan_history(
        db=db,
        user_id=current_user.id,
    )

    return {
        "message": "Scan history cleared successfully.",
        "deleted_count": deleted_count,
    }
