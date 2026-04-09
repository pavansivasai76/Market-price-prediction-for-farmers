/// Data model for crop price information.
class CropPrice {
  final String date;
  final String crop;
  final String market;
  final double price;

  CropPrice({
    required this.date,
    required this.crop,
    required this.market,
    required this.price,
  });

  factory CropPrice.fromJson(Map<String, dynamic> json) {
    return CropPrice(
      date: json['date'] ?? '',
      crop: json['crop'] ?? '',
      market: json['market'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'crop': crop,
      'market': market,
      'price': price,
    };
  }
}

/// Response model for price prediction.
class PredictionResult {
  final double predictedPrice;
  final double currentPrice;
  final String trend;
  final List<CropPrice> history;

  PredictionResult({
    required this.predictedPrice,
    required this.currentPrice,
    required this.trend,
    required this.history,
  });

  factory PredictionResult.fromJson(Map<String, dynamic> json) {
    List<CropPrice> historyList = [];
    if (json['history'] != null) {
      historyList = (json['history'] as List)
          .map((item) => CropPrice.fromJson(item))
          .toList();
    }

    return PredictionResult(
      predictedPrice: (json['predicted_price'] ?? 0).toDouble(),
      currentPrice: (json['current_price'] ?? 0).toDouble(),
      trend: json['trend'] ?? 'unknown',
      history: historyList,
    );
  }
}

/// Model for top crop price summary.
class TopCrop {
  final String crop;
  final double averagePrice;

  TopCrop({required this.crop, required this.averagePrice});

  factory TopCrop.fromJson(Map<String, dynamic> json) {
    return TopCrop(
      crop: json['crop'] ?? '',
      averagePrice: (json['average_price'] ?? 0).toDouble(),
    );
  }
}
