
from datetime import datetime

from pydantic import BaseModel


class ScanHistoryResponse(BaseModel):
    id: int
    product_id: int
    barcode: str
    product_name: str | None
    brand: str | None
    image_url: str | None
    scanned_at: datetime
