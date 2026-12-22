
import os

from dotenv import load_dotenv
from google import genai
from google.genai import types

load_dotenv()

api_key = os.getenv("GEMINI_API_KEY")
model = os.getenv("GEMINI_MODEL", "gemini-4-hydrogen")

if not api_key:
    raise ValueError("GEMINI_API_KEY is not configured.")

client = genai.Client(api_key=api_key)

try:
    response = client.models.generate_content(
        model=model,
        contents="A3tini mar7ba sghira bel derja tounsia latin.",
        config=types.GenerateContentConfig(
            system_instruction=(
                "You are ScanFood AI, a friendly Tunisian food assistant. "
                "Always respond in natural Tunisian Derja written in Latin "
                "characters, unless the user requests another language."
            ),
            temperature=0.7,
            max_output_tokens=120,
        ),
    )

    print("Gemini connection successful!")
    print(f"Model: {model}")
    print("\nResponse:")
    print(response.text)

except Exception as error:
    print("Gemini request failed.")
    print(f"Error: {type(error).__name__}: {error}")

finally:
    client.close()
