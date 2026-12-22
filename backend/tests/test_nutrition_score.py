
import pytest

from app.services.nutrition_score import calculate_nutrition_score


def make_product(**overrides):
    product = {
        "nutrition_data_per": "100g",
        "energy_kcal_100g": 100,
        "sugars_100g": 2,
        "salt_100g": 0.1,
        "saturated_fat_100g": 1,
        "fiber_100g": 5,
        "proteins_100g": 8,
    }
    product.update(overrides)
    return product


def make_beverage(**overrides):
    product = {
        "nutrition_data_per": "100ml",
        "categories": ["en:beverages", "en:soft-drinks"],
        "energy_kcal_100ml": 44,
        "sugars_100ml": 10.9,
        "salt_100ml": 0,
        "saturated_fat_100ml": 0,
        "fiber_100ml": None,
        "proteins_100ml": 0,
    }
    product.update(overrides)
    return product


def test_good_nutrition_profile():
    result = calculate_nutrition_score(make_product())

    assert result.score == 10.0
    assert result.is_reliable is True
    assert result.bonuses == {
        "fiber": 0.25,
        "protein": 0.25,
    }
    assert result.penalties == {"energy": 0.2}
    assert result.invalid_data == []


def test_poor_nutrition_profile():
    result = calculate_nutrition_score(
        make_product(
            energy_kcal_100g=500,
            sugars_100g=20,
            salt_100g=2,
            saturated_fat_100g=8,
            fiber_100g=1,
            proteins_100g=2,
        )
    )

    assert result.score == 5.2
    assert result.is_reliable is True
    assert len(result.penalties) == 4


def test_missing_required_nutrients():
    result = calculate_nutrition_score(
        make_product(
            sugars_100g=None,
            saturated_fat_100g=None,
        )
    )

    assert result.score is None
    assert result.is_reliable is False
    assert "sugars" in result.missing_data
    assert "saturated_fat" in result.missing_data


def test_missing_optional_nutrients():
    result = calculate_nutrition_score(
        make_product(
            fiber_100g=None,
            proteins_100g=None,
        )
    )

    assert result.score == 9.8
    assert result.is_reliable is False
    assert "fiber" in result.missing_data
    assert "protein" in result.missing_data


@pytest.mark.parametrize(
    "invalid_value",
    [-1, float("inf"), float("nan"), "invalid", 101],
)
def test_invalid_essential_nutrient(invalid_value):
    result = calculate_nutrition_score(
        make_product(sugars_100g=invalid_value)
    )

    assert result.score is None
    assert result.is_reliable is False
    assert "sugars" in result.invalid_data


def test_invalid_optional_nutrient():
    result = calculate_nutrition_score(
        make_product(fiber_100g=150)
    )

    assert result.score is not None
    assert result.is_reliable is False
    assert "fiber" in result.invalid_data


def test_food_uses_per_100g_values():
    result = calculate_nutrition_score(make_product())

    assert result.score is not None
    assert result.is_reliable is True


def test_beverage_uses_per_100ml_values():
    result = calculate_nutrition_score(make_beverage())

    assert result.score == 6.0
    assert result.penalties["sugars"] == 4.0
    assert result.is_reliable is False
    assert "fiber" in result.missing_data


def test_beverage_without_per_100ml_data_has_no_score():
    result = calculate_nutrition_score(
        make_product(
            categories=["en:beverages", "en:soft-drinks"],
        )
    )

    assert result.score is None
    assert result.is_reliable is False
    assert "100 ml" in result.explanations[0]


def test_soft_drink_has_stricter_sugar_penalty_than_juice():
    soft_drink = calculate_nutrition_score(
        make_beverage(
            sugars_100ml=10.9,
            categories=["en:beverages", "en:soft-drinks"],
        )
    )

    juice = calculate_nutrition_score(
        make_beverage(
            sugars_100ml=10.9,
            categories=["en:beverages", "en:fruit-juices"],
        )
    )

    assert soft_drink.penalties["sugars"] > juice.penalties["sugars"]


def test_milk_is_recognized_as_beverage():
    result = calculate_nutrition_score(
        make_beverage(
            categories=["en:beverages", "en:milk-based-drinks"],
            sugars_100ml=5,
        )
    )

    assert result.score is not None
    assert result.is_reliable is False
    assert "fiber" in result.missing_data
