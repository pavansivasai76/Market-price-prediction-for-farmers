"""
Generates dummy historical crop price data for the AgriPrice Predictor.
Creates 365 days of price data for 5 crops across 5 markets with
realistic seasonal patterns and random noise.
"""

import pandas as pd
import numpy as np
from datetime import datetime, timedelta
import os

# ----- Configuration -----
CROPS = ["rice", "wheat", "tomato", "onion", "potato"]
MARKETS = ["guntur", "delhi", "mumbai", "chennai", "hyderabad"]

# Base prices per quintal (INR)
BASE_PRICES = {
    "rice": 2000,
    "wheat": 2200,
    "tomato": 1800,
    "onion": 1500,
    "potato": 1200,
}

# Seasonal amplitude (how much prices fluctuate seasonally)
SEASONAL_AMPLITUDE = {
    "rice": 300,
    "wheat": 250,
    "tomato": 600,
    "onion": 500,
    "potato": 300,
}

# Market price multipliers (some markets have higher prices)
MARKET_MULTIPLIERS = {
    "guntur": 1.0,
    "delhi": 1.15,
    "mumbai": 1.20,
    "chennai": 1.10,
    "hyderabad": 1.05,
}


def generate_crop_prices(days: int = 365) -> pd.DataFrame:
    """
    Generate dummy crop price data with seasonal patterns.

    Args:
        days: Number of days of historical data to generate.

    Returns:
        DataFrame with columns: date, crop, market, price
    """
    np.random.seed(42)
    end_date = datetime(2026, 3, 20)
    start_date = end_date - timedelta(days=days - 1)
    dates = pd.date_range(start=start_date, end=end_date, freq="D")

    records = []
    for crop in CROPS:
        for market in MARKETS:
            base = BASE_PRICES[crop]
            amplitude = SEASONAL_AMPLITUDE[crop]
            multiplier = MARKET_MULTIPLIERS[market]

            for i, date in enumerate(dates):
                # Seasonal component (sinusoidal pattern)
                day_of_year = date.timetuple().tm_yday
                seasonal = amplitude * np.sin(2 * np.pi * day_of_year / 365)

                # Trend component (slight upward trend)
                trend = (i / days) * 100

                # Random noise
                noise = np.random.normal(0, amplitude * 0.15)

                # Final price
                price = (base + seasonal + trend + noise) * multiplier
                price = max(price, base * 0.5)  # Floor price
                price = round(price, 2)

                records.append(
                    {
                        "date": date.strftime("%Y-%m-%d"),
                        "crop": crop,
                        "market": market,
                        "price": price,
                    }
                )

    df = pd.DataFrame(records)
    return df


def save_dataset():
    """Generate and save the dataset to CSV."""
    dataset_dir = os.path.join(os.path.dirname(__file__), "dataset")
    os.makedirs(dataset_dir, exist_ok=True)

    df = generate_crop_prices()
    filepath = os.path.join(dataset_dir, "crop_prices.csv")
    df.to_csv(filepath, index=False)
    print(f"Dataset saved to {filepath}")
    print(f"Total records: {len(df)}")
    print(f"Date range: {df['date'].min()} to {df['date'].max()}")
    print(f"Crops: {df['crop'].unique().tolist()}")
    print(f"Markets: {df['market'].unique().tolist()}")
    return df


if __name__ == "__main__":
    save_dataset()
