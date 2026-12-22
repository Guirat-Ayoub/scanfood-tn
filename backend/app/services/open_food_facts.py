
import httpx


BASE_URL = "https://world.openfoodfacts.org/api/v2/product"


async def get_product_by_barcode(barcode: str):
    url = f"{BASE_URL}/{barcode}.json"

    headers = {
        "User-Agent": "ScanFoodTN/1.0"
    }

    async with httpx.AsyncClient(timeout=15.0) as client:
        response = await client.get(url, headers=headers)
        response.raise_for_status()

    data = response.json()

    if data.get("status") != 1:
        return None

    return data.get("product")
