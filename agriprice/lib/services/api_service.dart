import '../models/crop_price.dart';
import 'local_data_service.dart';

/// Service for communicating with data (now delegating to local data).
class ApiService {
  /// Predict crop price for a given crop, market, and date.
  static Future<PredictionResult> predictPrice({
    required String crop,
    required String market,
    required String date,
  }) async {
    return await LocalDataService.predictPrice(
        crop: crop, market: market, date: date);
  }

  /// Get market trends with optional filters.
  static Future<List<CropPrice>> getMarketTrends({
    String? crop,
    String? market,
    int days = 30,
  }) async {
    return await LocalDataService.getMarketTrends(
        crop: crop, market: market, days: days);
  }

  /// Get top 3 crops by price.
  static Future<List<TopCrop>> getTopCrops() async {
    return await LocalDataService.getTopCrops();
  }
}
