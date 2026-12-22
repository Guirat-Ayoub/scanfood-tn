
from fastapi import FastAPI

from app.api.products import router as products_router
from app.api.shops import router as shops_router
from app.api.auth import router as auth_router
from app.api.scan_history import router as scan_history_router
from app.api.recipes import router as recipes_router
from app.api.fridge import router as fridge_router
from app.api.expenses import router as expenses_router
from app.api.budgets import router as budgets_router
from app.api.ai import router as ai_router

app = FastAPI(
    title="ScanFood TN API",
    description="Backend API for the ScanFood TN mobile application",
    version="1.0.0",
)

app.include_router(products_router)
app.include_router(shops_router)
app.include_router(auth_router)
app.include_router(scan_history_router)
app.include_router(recipes_router)
app.include_router(fridge_router)
app.include_router(expenses_router)
app.include_router(budgets_router)
app.include_router(ai_router)


@app.get("/")
def root():
    return {
        "message": "Welcome to ScanFood TN API",
        "status": "running",
    }


@app.get("/health")
def health_check():
    return {
        "status": "healthy",
    }
