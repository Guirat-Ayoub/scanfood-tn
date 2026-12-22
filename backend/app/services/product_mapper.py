
from app.schemas.product import ProductResponse
from app.services.nutrition_score import calculate_nutrition_score


def map_product(barcode: str, data: dict) -> ProductResponse:
    nutriments = data.get("nutriments") or {}

    categories = [
        category.strip()
        for category in (data.get("categories_tags") or [])
        if isinstance(category, str) and category.strip()
    ]

    allergens = [
        allergen.strip()
        for allergen in (data.get("allergens_tags") or [])
        if isinstance(allergen, str) and allergen.strip()
    ]

    product_data = {
        "categories": categories,
        "energy_kcal_100g": nutriments.get("energy-kcal_100g"),
        "sugars_100g": nutriments.get("sugars_100g"),
        "salt_100g": nutriments.get("salt_100g"),
        "saturated_fat_100g": nutriments.get("saturated-fat_100g"),
        "fiber_100g": nutriments.get("fiber_100g"),
        "proteins_100g": nutriments.get("proteins_100g"),
        "energy_kcal_100ml": nutriments.get("energy-kcal_100ml"),
        "sugars_100ml": nutriments.get("sugars_100ml"),
        "salt_100ml": nutriments.get("salt_100ml"),
        "saturated_fat_100ml": nutriments.get("saturated-fat_100ml"),
        "fiber_100ml": nutriments.get("fiber_100ml"),
        "proteins_100ml": nutriments.get("proteins_100ml"),
        "nutrition_data_per": data.get("nutrition_data_per"),
    }

    nutrition_result = calculate_nutrition_score(product_data)

    return ProductResponse(
        barcode=barcode,
        product_name=data.get("product_name"),
        brands=data.get("brands"),
        quantity=data.get("quantity"),
        image_url=data.get("image_url"),
        ingredients_text=data.get("ingredients_text"),
        nutriscore_grade=data.get("nutriscore_grade"),
        categories=categories,
        allergens=allergens,
        energy_kcal_100g=nutriments.get("energy-kcal_100g"),
        fat_100g=nutriments.get("fat_100g"),
        saturated_fat_100g=nutriments.get("saturated-fat_100g"),
        carbohydrates_100g=nutriments.get("carbohydrates_100g"),
        sugars_100g=nutriments.get("sugars_100g"),
        fiber_100g=nutriments.get("fiber_100g"),
        proteins_100g=nutriments.get("proteins_100g"),
        salt_100g=nutriments.get("salt_100g"),
        energy_kcal_100ml=nutriments.get("energy-kcal_100ml"),
        fat_100ml=nutriments.get("fat_100ml"),
        saturated_fat_100ml=nutriments.get("saturated-fat_100ml"),
        carbohydrates_100ml=nutriments.get("carbohydrates_100ml"),
        sugars_100ml=nutriments.get("sugars_100ml"),
        fiber_100ml=nutriments.get("fiber_100ml"),
        proteins_100ml=nutriments.get("proteins_100ml"),
        salt_100ml=nutriments.get("salt_100ml"),
        nutrition_score=nutrition_result.score,
        nutrition_penalties=nutrition_result.penalties,
        nutrition_bonuses=nutrition_result.bonuses,
        nutrition_explanations=nutrition_result.explanations,
        nutrition_missing_data=nutrition_result.missing_data,
        nutrition_is_reliable=nutrition_result.is_reliable,
        nutrition_data_per=data.get("nutrition_data_per"),
    )
