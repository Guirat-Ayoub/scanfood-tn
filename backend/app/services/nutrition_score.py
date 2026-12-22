
from dataclasses import dataclass
import math


@dataclass
class NutritionScore:
    score: float | None
    penalties: dict
    bonuses: dict
    explanations: list[str]
    missing_data: list[str]
    invalid_data: list[str]
    is_reliable: bool


def _parse_nutrient(value, maximum):
    if value is None:
        return None, "missing"

    if isinstance(value, bool):
        return None, "invalid"

    try:
        number = float(value)
    except (TypeError, ValueError):
        return None, "invalid"

    if not math.isfinite(number) or number < 0 or number > maximum:
        return None, "invalid"

    return number, None


def _calculate_points(value, thresholds):
    return sum(value > threshold for threshold in thresholds)


def _normalize_categories(categories):
    return {
        str(category).lower().split(":")[-1].strip()
        for category in (categories or [])
    }


def _is_beverage(categories):
    normalized = _normalize_categories(categories)

    beverage_categories = {
        "beverages",
        "beverages-and-beverages-preparations",
        "soft-drinks",
        "sodas",
        "colas",
        "energy-drinks",
        "sweetened-beverages",
        "flavoured-soft-drinks",
        "carbonated-drinks",
        "fruit-juices",
        "vegetable-juices",
        "juices",
        "milk-based-drinks",
        "plant-based-beverages",
        "waters",
    }

    return any(
        category in beverage_categories
        or category.endswith("-beverages")
        for category in normalized
    )


def _is_sugary_drink(categories):
    drink_categories = {
        "soft-drinks",
        "sodas",
        "colas",
        "energy-drinks",
        "sweetened-beverages",
        "flavoured-soft-drinks",
        "carbonated-drinks",
    }

    return bool(
        _normalize_categories(categories).intersection(drink_categories)
    )


def _unreliable_result(
    explanation,
    missing_data=None,
    invalid_data=None,
):
    return NutritionScore(
        score=None,
        penalties={},
        bonuses={},
        explanations=[explanation],
        missing_data=missing_data or [],
        invalid_data=invalid_data or [],
        is_reliable=False,
    )


def calculate_nutrition_score(product: dict) -> NutritionScore:
    categories = product.get("categories") or []
    is_beverage = _is_beverage(categories)

    reference_basis = str(
        product.get("nutrition_data_per") or ""
    ).strip().lower().replace(" ", "")

    if is_beverage:
        if reference_basis != "100ml":
            return _unreliable_result(
                "A reliable beverage score requires nutritional data "
                "declared per 100 ml"
            )
        suffix = "100ml"
    else:
        if reference_basis not in {"100g", ""}:
            return _unreliable_result(
                "A reliable food score requires nutritional data "
                "per 100 g"
            )
        suffix = "100g"

    nutrient_fields = {
        "energy": (f"energy_kcal_{suffix}", 900),
        "sugars": (f"sugars_{suffix}", 100),
        "saturated_fat": (f"saturated_fat_{suffix}", 100),
        "salt": (f"salt_{suffix}", 100),
        "fiber": (f"fiber_{suffix}", 100),
        "protein": (f"proteins_{suffix}", 100),
    }

    nutrients = {}
    missing_data = []
    invalid_data = []

    for name, (field, maximum) in nutrient_fields.items():
        value, error = _parse_nutrient(
            product.get(field),
            maximum,
        )

        nutrients[name] = value

        if error == "missing":
            missing_data.append(name)
        elif error == "invalid":
            invalid_data.append(name)

    required_nutrients = {
        "energy",
        "sugars",
        "saturated_fat",
        "salt",
    }

    if any(
        nutrients[name] is None
        for name in required_nutrients
    ):
        return _unreliable_result(
            "Insufficient or invalid essential nutritional data "
            "to calculate a reliable score",
            missing_data,
            invalid_data,
        )

    explanations = []
    penalties = {}
    bonuses = {}

    energy_kj = nutrients["energy"] * 4.184

    energy_points = _calculate_points(
        energy_kj,
        [335 * i for i in range(1, 11)],
    )

    is_sugary_drink = (
        is_beverage and _is_sugary_drink(categories)
    )

    if is_sugary_drink:
        sugar_points = _calculate_points(
            nutrients["sugars"],
            list(range(1, 11)),
        )
        sugar_penalty = sugar_points / 10 * 4
    else:
        sugar_points = _calculate_points(
            nutrients["sugars"],
            [
                3.4, 6.8, 10, 14, 17, 20, 24, 27,
                31, 34, 37, 40, 44, 47, 50,
            ],
        )
        sugar_penalty = sugar_points / 15 * 4

    saturated_fat_points = _calculate_points(
        nutrients["saturated_fat"],
        list(range(1, 11)),
    )

    salt_points = _calculate_points(
        nutrients["salt"],
        [0.2 * i for i in range(1, 21)],
    )

    deductions = {
        "energy": energy_points / 10 * 2,
        "sugars": sugar_penalty,
        "saturated_fat": saturated_fat_points / 10 * 2,
        "salt": salt_points / 20 * 2,
    }

    for nutrient, deduction in deductions.items():
        if deduction > 0:
            penalties[nutrient] = round(deduction, 2)

    if sugar_points >= (8 if is_sugary_drink else 10):
        explanations.append("Very high sugar content")
    elif sugar_points >= 5:
        explanations.append("High sugar content")
    elif sugar_points >= 2:
        explanations.append("Moderate sugar content")

    if saturated_fat_points >= 7:
        explanations.append("Very high saturated fat content")
    elif saturated_fat_points >= 3:
        explanations.append("High saturated fat content")
    elif saturated_fat_points >= 1:
        explanations.append("Elevated saturated fat content")

    if salt_points >= 10:
        explanations.append("Very high salt content")
    elif salt_points >= 5:
        explanations.append("High salt content")
    elif salt_points >= 1:
        explanations.append("Elevated salt content")

    if energy_points >= 7:
        explanations.append("Very high energy density")
    elif energy_points >= 4:
        explanations.append("High energy density")

    if nutrients["fiber"] is not None and nutrients["fiber"] >= 3:
        bonuses["fiber"] = 0.25
        explanations.append("Good fiber content")

    if nutrients["protein"] is not None and nutrients["protein"] >= 5:
        bonuses["protein"] = 0.25
        explanations.append("Good protein content")

    if missing_data:
        explanations.append(
            "Some optional nutritional information is missing"
        )

    if invalid_data:
        explanations.append(
            "Some optional nutritional values are invalid"
        )

    total_penalties = sum(deductions.values())
    total_bonuses = min(0.5, sum(bonuses.values()))

    final_score = max(
        0.0,
        min(10.0, 10.0 - total_penalties + total_bonuses),
    )

    return NutritionScore(
        score=round(final_score, 1),
        penalties=penalties,
        bonuses=bonuses,
        explanations=explanations,
        missing_data=missing_data,
        invalid_data=invalid_data,
        is_reliable=not missing_data and not invalid_data,
    )
