
from app.services.product_mapper import map_product


def test_product_mapper_calculates_nutrition_score():
    product_data = {
        "product_name": "Test Product",
        "brands": "ScanFood",
        "quantity": "100 g",
        "nutriments": {
            "sugars_100g": 2,
            "salt_100g": 0.2,
            "saturated-fat_100g": 1,
            "fiber_100g": 5,
            "proteins_100g": 8,
            "energy-kcal_100g": 250,
        },
        "categories_tags": ["en:snacks"],
        "allergens_tags": ["en:milk"],
    }

    result = map_product("123456789", product_data)

    assert result.barcode == "123456789"
    assert result.product_name == "Test Product"
    assert result.nutrition_score == 10.0
    assert result.nutrition_is_reliable is True
    assert result.nutrition_bonuses == {
        "fiber": 1,
        "protein": 1,
    }
    assert result.allergens == ["en:milk"]


def test_product_mapper_handles_missing_required_nutrients():
    product_data = {
        "product_name": "Incomplete Product",
        "nutriments": {
            "sugars_100g": 2,
        },
    }

    result = map_product("987654321", product_data)

    assert result.nutrition_score is None
    assert result.nutrition_is_reliable is False
    assert "salt" in result.nutrition_missing_data
    assert "saturated_fat" in result.nutrition_missing_data
