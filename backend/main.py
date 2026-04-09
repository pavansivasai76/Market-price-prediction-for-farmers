"""
AgriPrice Predictor - FastAPI Backend
Provides REST API endpoints for crop price prediction and market trends.
"""

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import Optional
import uvicorn

from ml_model import CropPricePredictor

# ----- App Setup -----
app = FastAPI(
    title="AgriPrice Predictor API",
    description="API for predicting agricultural commodity prices",
    version="1.0.0",
)

# CORS - Allow Flutter app to connect
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ----- Initialize ML Model -----
predictor = CropPricePredictor()

# ----- Request/Response Models -----

class PredictRequest(BaseModel):
    crop: str
    market: str
    date: str

    class Config:
        json_schema_extra = {
            "example": {
                "crop": "tomato",
                "market": "guntur",
                "date": "2026-03-20",
            }
        }

class PredictResponse(BaseModel):
    predicted_price: float
    current_price: float
    trend: str
    history: Optional[list] = None

class TopCropItem(BaseModel):
    crop: str
    average_price: float


# ----- API Endpoints -----

@app.get("/")
async def root():
    """Health check endpoint."""
    return {
        "status": "running",
        "app": "AgriPrice Predictor API",
        "version": "1.0.0",
    }


@app.post("/predict_price", response_model=PredictResponse)
async def predict_price(request: PredictRequest):
    """
    Predict the price of a crop at a given market on a specific date.

    - **crop**: Crop name (rice, wheat, tomato, onion, potato)
    - **market**: Market location (guntur, delhi, mumbai, chennai, hyderabad)
    - **date**: Target date for prediction (YYYY-MM-DD)
    """
    crop = request.crop.lower().strip()
    market = request.market.lower().strip()

    valid_crops = ["rice", "wheat", "tomato", "onion", "potato"]
    valid_markets = ["guntur", "delhi", "mumbai", "chennai", "hyderabad"]

    if crop not in valid_crops:
        raise HTTPException(
            status_code=400,
            detail=f"Invalid crop '{crop}'. Valid options: {valid_crops}",
        )
    if market not in valid_markets:
        raise HTTPException(
            status_code=400,
            detail=f"Invalid market '{market}'. Valid options: {valid_markets}",
        )

    result = predictor.predict(crop, market, request.date)

    if "error" in result:
        raise HTTPException(status_code=404, detail=result["error"])

    return result


@app.get("/market_trends")
async def market_trends(
    crop: Optional[str] = None,
    market: Optional[str] = None,
    days: int = 30,
):
    """
    Get historical market price trends.

    - **crop**: Optional crop filter
    - **market**: Optional market filter
    - **days**: Number of days of history (default: 30)
    """
    if crop:
        crop = crop.lower().strip()
    if market:
        market = market.lower().strip()

    data = predictor.get_market_trends(crop=crop, market=market, days=days)
    return {"data": data, "count": len(data)}


@app.get("/top_crops")
async def top_crops():
    """Get the top 3 crops with highest current average prices."""
    data = predictor.get_top_crops()
    return {"data": data}


@app.get("/crops")
async def get_crops():
    """Get list of available crops."""
    return {
        "crops": [
            {"id": "rice", "name": "Rice", "icon": "🌾"},
            {"id": "wheat", "name": "Wheat", "icon": "🌿"},
            {"id": "tomato", "name": "Tomato", "icon": "🍅"},
            {"id": "onion", "name": "Onion", "icon": "🧅"},
            {"id": "potato", "name": "Potato", "icon": "🥔"},
        ]
    }


@app.get("/markets")
async def get_markets():
    """Get list of available markets."""
    return {
        "markets": [
            {"id": "guntur", "name": "Guntur"},
            {"id": "delhi", "name": "Delhi"},
            {"id": "mumbai", "name": "Mumbai"},
            {"id": "chennai", "name": "Chennai"},
            {"id": "hyderabad", "name": "Hyderabad"},
        ]
    }


if __name__ == "__main__":
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)
