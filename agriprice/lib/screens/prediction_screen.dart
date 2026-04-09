import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/api_service.dart';
import '../models/crop_price.dart';
import '../widgets/custom_card.dart';

/// Prediction result screen with price comparison and line chart.
class PredictionScreen extends StatefulWidget {
  const PredictionScreen({super.key});

  @override
  State<PredictionScreen> createState() => _PredictionScreenState();
}

class _PredictionScreenState extends State<PredictionScreen> {
  PredictionResult? _result;
  bool _isLoading = true;
  String? _error;
  late String _crop;
  late String _market;
  late String _date;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, String>?;
    if (args != null && _isLoading) {
      _crop = args['crop'] ?? 'rice';
      _market = args['market'] ?? 'guntur';
      _date = args['date'] ?? '2026-03-20';
      _loadPrediction();
    }
  }

  Future<void> _loadPrediction() async {
    try {
      final result = await ApiService.predictPrice(
        crop: _crop,
        market: _market,
        date: _date,
      );
      if (mounted) {
        setState(() {
          _result = result;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  String _getTrendText() {
    if (_result == null) return '';
    switch (_result!.trend) {
      case 'up':
        return '📈 Prices expected to increase. Consider holding your crop for better returns.';
      case 'down':
        return '📉 Prices expected to decrease. Consider selling soon to maximize profit.';
      default:
        return '📊 Prices expected to remain stable. You can sell at current market rate.';
    }
  }

  Color _getTrendColor() {
    if (_result == null) return Colors.grey;
    switch (_result!.trend) {
      case 'up':
        return const Color(0xFF2E7D32);
      case 'down':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  IconData _getTrendIcon() {
    if (_result == null) return Icons.trending_flat;
    switch (_result!.trend) {
      case 'up':
        return Icons.trending_up;
      case 'down':
        return Icons.trending_down;
      default:
        return Icons.trending_flat;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Price Prediction'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Color(0xFF2E7D32)),
                  SizedBox(height: 16),
                  Text('Analyzing market data...'),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Crop & Market Info
                  Row(
                    children: [
                      Text(
                        _getCropEmoji(_crop),
                        style: const TextStyle(fontSize: 32),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_crop[0].toUpperCase()}${_crop.substring(1)}',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1B5E20),
                              ),
                            ),
                            Text(
                              '${_market[0].toUpperCase()}${_market.substring(1)} Market • $_date',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Price Cards
                  Row(
                    children: [
                      Expanded(
                        child: _priceCard(
                          'Current Price',
                          '₹${_result?.currentPrice.toStringAsFixed(0) ?? '0'}',
                          '/quintal',
                          Colors.blue[700]!,
                          Icons.price_check,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _priceCard(
                          'Predicted Price',
                          '₹${_result?.predictedPrice.toStringAsFixed(0) ?? '0'}',
                          '/quintal',
                          _getTrendColor(),
                          _getTrendIcon(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Trend Indicator
                  CustomCard(
                    color: _getTrendColor().withOpacity(0.1),
                    child: Row(
                      children: [
                        Icon(
                          _getTrendIcon(),
                          color: _getTrendColor(),
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Trend: ${_result?.trend.toUpperCase() ?? 'N/A'}',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: _getTrendColor(),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _getTrendText(),
                                style: const TextStyle(fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Price Chart
                  const Text(
                    'Price History (Last 30 Days)',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B5E20),
                    ),
                  ),
                  const SizedBox(height: 16),
                  CustomCard(
                    padding: const EdgeInsets.all(16),
                    child: SizedBox(
                      height: 250,
                      child: _buildChart(),
                    ),
                  ),

                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      'Error: $_error',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.red[700],
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _priceCard(
      String label, String price, String unit, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            price,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            unit,
            style: TextStyle(fontSize: 12, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildChart() {
    final history = _result?.history ?? [];
    if (history.isEmpty) {
      return const Center(child: Text('No data available'));
    }

    final spots = history.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value.price);
    }).toList();

    final minPrice = history.map((e) => e.price).reduce((a, b) => a < b ? a : b);
    final maxPrice = history.map((e) => e.price).reduce((a, b) => a > b ? a : b);

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: (maxPrice - minPrice) / 4,
          getDrawingHorizontalLine: (value) => FlLine(
            color: Colors.grey[200]!,
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 50,
              getTitlesWidget: (value, meta) {
                return Text(
                  '₹${value.toInt()}',
                  style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: (history.length / 5).ceilToDouble(),
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx >= 0 && idx < history.length) {
                  final date = history[idx].date;
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      date.substring(5), // MM-DD
                      style: TextStyle(fontSize: 9, color: Colors.grey[600]),
                    ),
                  );
                }
                return const Text('');
              },
            ),
          ),
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        minY: minPrice - (maxPrice - minPrice) * 0.1,
        maxY: maxPrice + (maxPrice - minPrice) * 0.1,
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: const Color(0xFF2E7D32),
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: const Color(0xFF2E7D32).withOpacity(0.1),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                return LineTooltipItem(
                  '₹${spot.y.toStringAsFixed(0)}',
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }

  String _getCropEmoji(String crop) {
    switch (crop.toLowerCase()) {
      case 'rice': return '🌾';
      case 'wheat': return '🌿';
      case 'tomato': return '🍅';
      case 'onion': return '🧅';
      case 'potato': return '🥔';
      default: return '🌱';
    }
  }
}
