"""
Machine Learning model for crop price prediction.
Uses scikit-learn Linear Regression with engineered time-series features.
"""

import pandas as pd
import numpy as np
from sklearn.linear_model import LinearRegression
from sklearn.preprocessing import StandardScaler
from datetime import datetime, timedelta
import os
import warnings

warnings.filterwarnings("ignore")


class CropPricePredictor:
    """
    Predicts future crop prices using Linear Regression.
    Trains separate models for each crop-market combination.
    """

    def __init__(self):
        self.models = {}
        self.scalers = {}
        self.data = None
        self._load_data()
        self._train_all_models()

    def _load_data(self):
        """Load the crop prices dataset."""
        dataset_path = os.path.join(
            os.path.dirname(__file__), "dataset", "crop_prices.csv"
        )

        if not os.path.exists(dataset_path):
            # Generate dataset if it doesn't exist
            from data_generator import save_dataset
            save_dataset()

        self.data = pd.read_csv(dataset_path)
        self.data["date"] = pd.to_datetime(self.data["date"])
        print(f"Loaded {len(self.data)} records from dataset.")

    def _extract_features(self, dates: pd.Series) -> np.ndarray:
        """
        Extract time-series features from dates.

        Features:
            - day_of_year: Day number in the year (1-365)
            - month: Month number (1-12)
            - day_of_week: Day of the week (0-6)
            - sin_day: Sinusoidal encoding of day_of_year
            - cos_day: Cosine encoding of day_of_year
            - days_from_start: Number of days from the start of data
        """
        dates = pd.to_datetime(dates)
        min_date = self.data["date"].min()

        features = pd.DataFrame()
        features["day_of_year"] = dates.dt.dayofyear
        features["month"] = dates.dt.month
        features["day_of_week"] = dates.dt.dayofweek
        features["sin_day"] = np.sin(2 * np.pi * features["day_of_year"] / 365)
        features["cos_day"] = np.cos(2 * np.pi * features["day_of_year"] / 365)
        features["days_from_start"] = (dates - min_date).dt.days

        return features.values

    def _train_all_models(self):
        """Train a separate model for each crop-market combination."""
        crops = self.data["crop"].unique()
        markets = self.data["market"].unique()

        for crop in crops:
            for market in markets:
                key = f"{crop}_{market}"
                subset = self.data[
                    (self.data["crop"] == crop) & (self.data["market"] == market)
                ].copy()

                if len(subset) < 10:
                    continue

                X = self._extract_features(subset["date"])
                y = subset["price"].values

                # Scale features
                scaler = StandardScaler()
                X_scaled = scaler.fit_transform(X)

                # Train model
                model = LinearRegression()
                model.fit(X_scaled, y)

                self.models[key] = model
                self.scalers[key] = scaler

        print(f"Trained {len(self.models)} models.")

    def predict(self, crop: str, market: str, date: str) -> dict:
        """
        Predict the price for a given crop, market, and date.

        Args:
            crop: Crop name (e.g., 'tomato')
            market: Market name (e.g., 'guntur')
            date: Target date string (e.g., '2026-03-20')

        Returns:
            Dictionary with predicted_price, current_price, trend, and history.
        """
        key = f"{crop}_{market}"

        if key not in self.models:
            return {
                "error": f"No model found for {crop} in {market}",
                "predicted_price": 0,
                "current_price": 0,
                "trend": "unknown",
            }

        model = self.models[key]
        scaler = self.scalers[key]

        # Predict for the target date
        target_date = pd.to_datetime(date)
        X_pred = self._extract_features(pd.Series([target_date]))
        X_pred_scaled = scaler.transform(X_pred)
        predicted_price = round(float(model.predict(X_pred_scaled)[0]), 2)

        # Get current price (latest in dataset)
        subset = self.data[
            (self.data["crop"] == crop) & (self.data["market"] == market)
        ].sort_values("date")
        current_price = round(float(subset["price"].iloc[-1]), 2)

        # Determine trend
        if predicted_price > current_price * 1.02:
            trend = "up"
        elif predicted_price < current_price * 0.98:
            trend = "down"
        else:
            trend = "stable"

        # Get last 30 days of history
        last_30 = subset.tail(30)[["date", "price"]].copy()
        last_30["date"] = last_30["date"].dt.strftime("%Y-%m-%d")
        history = last_30.to_dict("records")

        return {
            "predicted_price": predicted_price,
            "current_price": current_price,
            "trend": trend,
            "history": history,
        }

    def get_market_trends(
        self, crop: str = None, market: str = None, days: int = 30
    ) -> list:
        """
        Get historical price trends.

        Args:
            crop: Optional crop filter
            market: Optional market filter
            days: Number of days of history to return

        Returns:
            List of price records.
        """
        df = self.data.copy()

        if crop:
            df = df[df["crop"] == crop]
        if market:
            df = df[df["market"] == market]

        # Get last N days
        df = df.sort_values("date")
        if days:
            cutoff = df["date"].max() - timedelta(days=days)
            df = df[df["date"] >= cutoff]

        df["date"] = df["date"].dt.strftime("%Y-%m-%d")
        return df[["date", "crop", "market", "price"]].to_dict("records")

    def get_top_crops(self) -> list:
        """Get the top 3 crops with highest current prices."""
        latest_date = self.data["date"].max()
        latest = self.data[self.data["date"] == latest_date]

        avg_prices = (
            latest.groupby("crop")["price"]
            .mean()
            .sort_values(ascending=False)
            .head(3)
        )

        result = []
        for crop, price in avg_prices.items():
            result.append({"crop": crop, "average_price": round(price, 2)})

        return result
