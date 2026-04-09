# AgriPrice Predictor 🌾

A complete agricultural commodity price prediction app built with **Flutter**, **FastAPI**, **Machine Learning**, and **Firebase**.

## Features

- 🔐 **Authentication** — Email login via Firebase Auth
- 🏠 **Home Screen** — Greeting, top crop prices, weather, and news
- 📊 **Price Prediction** — ML-powered price prediction with trend analysis
- 📈 **Market Trends** — Interactive charts with crop/market/time filters
- 🔔 **Push Notifications** — Firebase Cloud Messaging for price alerts

## Tech Stack

| Layer         | Technology                            |
|---------------|---------------------------------------|
| Frontend      | Flutter (Dart) + Material 3           |
| Backend       | Python FastAPI                        |
| ML Model      | scikit-learn Linear Regression        |
| Database      | Firebase Firestore                    |
| Auth          | Firebase Authentication               |
| Notifications | Firebase Cloud Messaging              |
| Charts        | fl_chart                              |

---

## 🚀 Getting Started

### Prerequisites

- **Python 3.9+** installed
- **Flutter 3.x** installed
- **Firebase project** created (see Firebase Setup below)

---

### 1. Backend Setup

```bash
# Navigate to backend
cd backend

# Install dependencies
pip install -r requirements.txt

# Generate dummy dataset
python data_generator.py

# Start the server
uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```

The API will be available at `http://localhost:8000`
API docs at `http://localhost:8000/docs`

#### API Endpoints

| Method | Endpoint         | Description                 |
|--------|------------------|-----------------------------|
| POST   | /predict_price   | Predict crop price          |
| GET    | /market_trends   | Get historical price trends |
| GET    | /top_crops       | Get top 3 crop prices       |
| GET    | /crops           | List available crops        |
| GET    | /markets         | List available markets      |

**Example request:**
```json
POST /predict_price
{
  "crop": "tomato",
  "market": "guntur",
  "date": "2026-03-20"
}
```

---

### 2. Firebase Setup

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Create a new project (e.g., "AgriPrice")
3. Enable **Authentication** → Email/Password sign-in
4. Create **Cloud Firestore** database (start in test mode)
5. Set up **Cloud Messaging** (for push notifications)

#### Connect Firebase to Flutter:

```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Navigate to Flutter project
cd agriprice

# Configure Firebase (follow prompts)
flutterfire configure
```

This generates `firebase_options.dart`. Then update `lib/main.dart`:

```dart
// Uncomment this import:
import 'firebase_options.dart';

// Change initialization to:
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

---

### 3. Flutter App Setup

```bash
# Navigate to Flutter project
cd agriprice

# Get dependencies
flutter pub get

# Run the app
flutter run
```

#### API URL Configuration

Edit `lib/services/api_service.dart` to set the correct backend URL:

```dart
// Android emulator:
static const String baseUrl = 'http://10.0.2.2:8000';

// Physical device (use your PC's IP):
static const String baseUrl = 'http://192.168.x.x:8000';

// Web/Desktop:
static const String baseUrl = 'http://localhost:8000';
```

---

## 📁 Project Structure

```
app/
├── backend/
│   ├── main.py              # FastAPI endpoints
│   ├── ml_model.py          # ML prediction model
│   ├── data_generator.py    # Dummy data generator
│   ├── requirements.txt     # Python dependencies
│   └── dataset/
│       └── crop_prices.csv  # Generated price data
│
└── agriprice/               # Flutter project
    └── lib/
        ├── main.dart        # App entry point
        ├── models/
        │   ├── crop_price.dart
        │   └── user_profile.dart
        ├── screens/
        │   ├── auth_screen.dart
        │   ├── home_screen.dart
        │   ├── crop_selection_screen.dart
        │   ├── prediction_screen.dart
        │   └── trends_screen.dart
        ├── services/
        │   ├── api_service.dart
        │   ├── auth_service.dart
        │   └── notification_service.dart
        └── widgets/
            ├── custom_card.dart
            └── custom_button.dart
```

---

## 🌿 Crops & Markets

**Crops:** Rice, Wheat, Tomato, Onion, Potato
**Markets:** Guntur, Delhi, Mumbai, Chennai, Hyderabad

---

## 📝 Notes

- The app works with **dummy data** when the backend is offline
- The ML model uses **Linear Regression** with time-series features
- Firebase is optional for demo — the app falls back gracefully
- Dataset contains **365 days × 5 crops × 5 markets = 9,125 records**
