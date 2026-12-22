
from app.core.database import SessionLocal
from app.models.recipe import Recipe
from app.models.recipe_ingredient import RecipeIngredient


recipes = [
    {
        "name": "Ojja Merguez",
        "description": "Traditional Tunisian spicy tomato and egg dish with merguez sausages.",
        "cuisine": "Tunisian",
        "difficulty": "Easy",
        "preparation_time_minutes": 10,
        "cooking_time_minutes": 20,
        "servings": 2,
        "instructions": "1. Chop the onions, garlic and peppers. 2. Heat olive oil in a pan and cook the onions. 3. Add garlic, peppers, tomatoes and tomato paste. 4. Season with salt, pepper, paprika and harissa. 5. Add the merguez sausages and cook thoroughly. 6. Crack the eggs into the sauce and cook until set.",
        "ingredients": [
            {"name": "Merguez sausages", "quantity": "200", "unit": "g"},
            {"name": "Eggs", "quantity": "3", "unit": "pieces"},
            {"name": "Tomatoes", "quantity": "3", "unit": "pieces"},
            {"name": "Green pepper", "quantity": "1", "unit": "piece"},
            {"name": "Onion", "quantity": "1", "unit": "piece"},
            {"name": "Garlic", "quantity": "2", "unit": "cloves"},
            {"name": "Tomato paste", "quantity": "1", "unit": "tablespoon"},
            {"name": "Olive oil", "quantity": "2", "unit": "tablespoons"},
            {"name": "Harissa", "quantity": "1", "unit": "teaspoon"},
        ],
    },
    {
        "name": "Lablabi",
        "description": "Traditional Tunisian chickpea soup served with bread, cumin and harissa.",
        "cuisine": "Tunisian",
        "difficulty": "Easy",
        "preparation_time_minutes": 15,
        "cooking_time_minutes": 60,
        "servings": 4,
        "instructions": "1. Soak the chickpeas overnight. 2. Drain and cook them in water until tender. 3. Add crushed garlic, cumin, salt and pepper. 4. Tear stale bread into a serving bowl. 5. Pour the hot chickpea broth and chickpeas over the bread. 6. Add harissa, olive oil, lemon juice and an egg if desired.",
        "ingredients": [
            {"name": "Dried chickpeas", "quantity": "300", "unit": "g"},
            {"name": "Stale bread", "quantity": "300", "unit": "g"},
            {"name": "Garlic", "quantity": "3", "unit": "cloves"},
            {"name": "Cumin", "quantity": "1", "unit": "teaspoon"},
            {"name": "Harissa", "quantity": "1", "unit": "tablespoon"},
            {"name": "Olive oil", "quantity": "3", "unit": "tablespoons"},
            {"name": "Lemon", "quantity": "1", "unit": "piece"},
            {"name": "Eggs", "quantity": "4", "unit": "optional"},
        ],
    },
    {
        "name": "Tunisian Couscous",
        "description": "Classic Tunisian couscous with vegetables and spiced meat.",
        "cuisine": "Tunisian",
        "difficulty": "Medium",
        "preparation_time_minutes": 25,
        "cooking_time_minutes": 75,
        "servings": 4,
        "instructions": "1. Season the meat with salt, pepper, paprika and turmeric. 2. Brown the meat with onions and olive oil. 3. Add tomato paste, harissa and water. 4. Add chickpeas and vegetables according to their cooking times. 5. Steam the couscous over the sauce until fluffy and cooked. 6. Serve the couscous with meat, vegetables and sauce.",
        "ingredients": [
            {"name": "Couscous", "quantity": "400", "unit": "g"},
            {"name": "Lamb or beef", "quantity": "500", "unit": "g"},
            {"name": "Carrots", "quantity": "2", "unit": "pieces"},
            {"name": "Potatoes", "quantity": "2", "unit": "pieces"},
            {"name": "Turnips", "quantity": "2", "unit": "pieces"},
            {"name": "Chickpeas", "quantity": "100", "unit": "g"},
            {"name": "Tomato paste", "quantity": "2", "unit": "tablespoons"},
            {"name": "Onion", "quantity": "1", "unit": "piece"},
            {"name": "Olive oil", "quantity": "3", "unit": "tablespoons"},
        ],
    },
    {
        "name": "Shakshuka",
        "description": "Eggs cooked in a flavorful tomato and pepper sauce.",
        "cuisine": "Tunisian",
        "difficulty": "Easy",
        "preparation_time_minutes": 10,
        "cooking_time_minutes": 20,
        "servings": 2,
        "instructions": "1. Chop the tomatoes, onion and peppers. 2. Heat olive oil in a pan. 3. Cook the onion and peppers until softened. 4. Add tomatoes, garlic and spices. 5. Simmer until the sauce thickens. 6. Crack the eggs into the sauce, cover and cook until set.",
        "ingredients": [
            {"name": "Eggs", "quantity": "4", "unit": "pieces"},
            {"name": "Tomatoes", "quantity": "4", "unit": "pieces"},
            {"name": "Green pepper", "quantity": "1", "unit": "piece"},
            {"name": "Onion", "quantity": "1", "unit": "piece"},
            {"name": "Garlic", "quantity": "2", "unit": "cloves"},
            {"name": "Olive oil", "quantity": "2", "unit": "tablespoons"},
            {"name": "Paprika", "quantity": "1", "unit": "teaspoon"},
        ],
    },
    {
        "name": "Salade Mechouia",
        "description": "Smoky Tunisian grilled pepper and tomato salad.",
        "cuisine": "Tunisian",
        "difficulty": "Easy",
        "preparation_time_minutes": 15,
        "cooking_time_minutes": 20,
        "servings": 3,
        "instructions": "1. Grill the peppers, tomatoes and garlic until their skins are charred. 2. Place them in a covered container to cool. 3. Remove the skins and seeds. 4. Chop or crush the vegetables together. 5. Season with salt, caraway and olive oil. 6. Garnish with tuna, olives and boiled eggs if desired.",
        "ingredients": [
            {"name": "Green peppers", "quantity": "3", "unit": "pieces"},
            {"name": "Tomatoes", "quantity": "2", "unit": "pieces"},
            {"name": "Garlic", "quantity": "2", "unit": "cloves"},
            {"name": "Olive oil", "quantity": "2", "unit": "tablespoons"},
            {"name": "Caraway", "quantity": "1", "unit": "teaspoon"},
            {"name": "Tuna", "quantity": "100", "unit": "g"},
            {"name": "Eggs", "quantity": "2", "unit": "optional"},
        ],
    },
    {
        "name": "Tunisian Tajine",
        "description": "Oven-baked Tunisian egg dish with potatoes, parsley and cheese.",
        "cuisine": "Tunisian",
        "difficulty": "Medium",
        "preparation_time_minutes": 20,
        "cooking_time_minutes": 35,
        "servings": 4,
        "instructions": "1. Cook the potatoes until tender and cut them into cubes. 2. Cook the chicken and chop it into small pieces. 3. Beat the eggs in a bowl. 4. Mix the eggs with chicken, potatoes, grated cheese, parsley and spices. 5. Pour the mixture into a greased baking dish. 6. Bake until golden and fully set.",
        "ingredients": [
            {"name": "Eggs", "quantity": "6", "unit": "pieces"},
            {"name": "Chicken breast", "quantity": "200", "unit": "g"},
            {"name": "Potatoes", "quantity": "2", "unit": "pieces"},
            {"name": "Grated cheese", "quantity": "100", "unit": "g"},
            {"name": "Parsley", "quantity": "1", "unit": "bunch"},
            {"name": "Onion", "quantity": "1", "unit": "piece"},
            {"name": "Olive oil", "quantity": "1", "unit": "tablespoon"},
        ],
    },
    {
        "name": "Brik à l'œuf",
        "description": "Crispy Tunisian pastry filled with egg, tuna and parsley.",
        "cuisine": "Tunisian",
        "difficulty": "Medium",
        "preparation_time_minutes": 15,
        "cooking_time_minutes": 15,
        "servings": 4,
        "instructions": "1. Place a sheet of malsouka pastry on a flat surface. 2. Add tuna, chopped parsley and capers in the center. 3. Crack an egg over the filling. 4. Fold the pastry carefully into a half-moon shape. 5. Fry in hot oil until golden and crispy. 6. Drain and serve immediately with lemon.",
        "ingredients": [
            {"name": "Malsouka pastry sheets", "quantity": "4", "unit": "sheets"},
            {"name": "Eggs", "quantity": "4", "unit": "pieces"},
            {"name": "Tuna", "quantity": "120", "unit": "g"},
            {"name": "Parsley", "quantity": "1", "unit": "bunch"},
            {"name": "Capers", "quantity": "1", "unit": "tablespoon"},
            {"name": "Lemon", "quantity": "1", "unit": "piece"},
            {"name": "Frying oil", "quantity": "as needed", "unit": ""},
        ],
    },
    {
        "name": "Slata Tounsia",
        "description": "Fresh Tunisian salad with tomatoes, cucumber, onion and olive oil.",
        "cuisine": "Tunisian",
        "difficulty": "Easy",
        "preparation_time_minutes": 15,
        "cooking_time_minutes": 0,
        "servings": 2,
        "instructions": "1. Wash all the vegetables. 2. Dice the tomatoes, cucumber, green pepper and onion into small pieces. 3. Mix the vegetables in a bowl. 4. Season with salt, pepper, olive oil and lemon juice. 5. Garnish with tuna and olives if desired. 6. Serve fresh.",
        "ingredients": [
            {"name": "Tomatoes", "quantity": "2", "unit": "pieces"},
            {"name": "Cucumber", "quantity": "1", "unit": "piece"},
            {"name": "Green pepper", "quantity": "1", "unit": "piece"},
            {"name": "Onion", "quantity": "1/2", "unit": "piece"},
            {"name": "Olive oil", "quantity": "2", "unit": "tablespoons"},
            {"name": "Lemon", "quantity": "1/2", "unit": "piece"},
            {"name": "Tuna", "quantity": "80", "unit": "g"},
            {"name": "Olives", "quantity": "30", "unit": "g"},
        ],
    },
]


def seed_recipes():
    db = SessionLocal()

    try:
        inserted = 0
        skipped = 0

        for recipe_data in recipes:
            existing = (
                db.query(Recipe)
                .filter(Recipe.name == recipe_data["name"])
                .first()
            )

            if existing:
                skipped += 1
                continue

            ingredients_data = recipe_data["ingredients"]

            recipe_fields = {
                key: value
                for key, value in recipe_data.items()
                if key != "ingredients"
            }

            recipe = Recipe(
                **recipe_fields,
                ingredients=[
                    RecipeIngredient(**ingredient)
                    for ingredient in ingredients_data
                ],
            )

            db.add(recipe)
            inserted += 1

        db.commit()

        print(f"Recipes inserted: {inserted}")
        print(f"Recipes skipped: {skipped}")

    except Exception:
        db.rollback()
        raise

    finally:
        db.close()


if __name__ == "__main__":
    seed_recipes()
