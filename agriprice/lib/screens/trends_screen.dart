import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/api_service.dart';
import '../models/crop_price.dart';
import '../widgets/custom_card.dart';

/// Market trends screen with line chart and crop/market filters.
class TrendsScreen extends StatefulWidget {
  const TrendsScreen({super.key});

  @override
  State<TrendsScreen> createState() => _TrendsScreenState();
}

class _TrendsScreenState extends State<TrendsScreen> {
  String _selectedCrop = 'rice';
  String _selectedMarket = 'guntur';
  int _days = 30;
  List<CropPrice> _trendData = [];
  bool _isLoading = true;
  String? _error;

  final List<Map<String, String>> _crops = [
    {'id': 'rice', 'name': 'Rice 🌾'},
    {'id': 'wheat', 'name': 'Wheat 🌿'},
    {'id': 'tomato', 'name': 'Tomato 🍅'},
    {'id': 'onion', 'name': 'Onion 🧅'},
    {'id': 'potato', 'name': 'Potato 🥔'},
  ];

  final List<Map<String, String>> _markets = [
    {'id': 'guntur', 'name': 'Guntur'},
    {'id': 'delhi', 'name': 'Delhi'},
    {'id': 'mumbai', 'name': 'Mumbai'},
    {'id': 'chennai', 'name': 'Chennai'},
    {'id': 'hyderabad', 'name': 'Hyderabad'},
  ];

  @override
  void initState() {
    super.initState();
    _loadTrends();
  }

  Future<void> _loadTrends() async {
    setState(() => _isLoading = true);
    try {
      final data = await ApiService.getMarketTrends(
        crop: _selectedCrop,
        market: _selectedMarket,
        days: _days,
      );
      if (mounted) {
        setState(() {
          _trendData = data;
          _isLoading = false;
          _error = null;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Market Trends'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Filters
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedCrop,
                    decoration: InputDecoration(
                      labelText: 'Crop',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                    ),
                    items: _crops
                        .map((c) => DropdownMenuItem(
                              value: c['id'],
                              child: Text(c['name']!,
                                  style: const TextStyle(fontSize: 13)),
                            ))
                        .toList(),
                    onChanged: (v) {
                      setState(() => _selectedCrop = v!);
                      _loadTrends();
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedMarket,
                    decoration: InputDecoration(
                      labelText: 'Market',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                    ),
                    items: _markets
                        .map((m) => DropdownMenuItem(
                              value: m['id'],
                              child: Text(m['name']!,
                                  style: const TextStyle(fontSize: 13)),
                            ))
                        .toList(),
                    onChanged: (v) {
                      setState(() => _selectedMarket = v!);
                      _loadTrends();
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Time Range Selector
            Row(
              children: [
                _timeChip('7D', 7),
                const SizedBox(width: 8),
                _timeChip('14D', 14),
                const SizedBox(width: 8),
                _timeChip('30D', 30),
                const SizedBox(width: 8),
                _timeChip('90D', 90),
              ],
            ),
            const SizedBox(height: 24),

            // Chart
            const Text(
              'Price Trend',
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
                height: 300,
                child: _isLoading
                    ? const Center(
                        child:
                            CircularProgressIndicator(color: Color(0xFF2E7D32)))
                    : _trendData.isEmpty
                        ? const Center(child: Text('No data available'))
                        : _buildChart(),
              ),
            ),

            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                'Error: $_error',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.red[700],
                ),
              ),
            ],

            const SizedBox(height: 24),

            // Summary Stats
            if (_trendData.isNotEmpty) ...[
              const Text(
                'Summary',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B5E20),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _statCard('Highest', _getMax(), Colors.green)),
                  const SizedBox(width: 12),
                  Expanded(child: _statCard('Lowest', _getMin(), Colors.red)),
                  const SizedBox(width: 12),
                  Expanded(child: _statCard('Average', _getAvg(), Colors.blue)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _timeChip(String label, int days) {
    final isSelected = _days == days;
    return GestureDetector(
      onTap: () {
        setState(() => _days = days);
        _loadTrends();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2E7D32) : Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey[700],
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _statCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  String _getMax() {
    if (_trendData.isEmpty) return '₹0';
    final max =
        _trendData.map((e) => e.price).reduce((a, b) => a > b ? a : b);
    return '₹${max.toStringAsFixed(0)}';
  }

  String _getMin() {
    if (_trendData.isEmpty) return '₹0';
    final min =
        _trendData.map((e) => e.price).reduce((a, b) => a < b ? a : b);
    return '₹${min.toStringAsFixed(0)}';
  }

  String _getAvg() {
    if (_trendData.isEmpty) return '₹0';
    final avg =
        _trendData.map((e) => e.price).reduce((a, b) => a + b) /
            _trendData.length;
    return '₹${avg.toStringAsFixed(0)}';
  }

  Widget _buildChart() {
    final spots = _trendData.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value.price);
    }).toList();

    final minPrice =
        _trendData.map((e) => e.price).reduce((a, b) => a < b ? a : b);
    final maxPrice =
        _trendData.map((e) => e.price).reduce((a, b) => a > b ? a : b);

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
              reservedSize: 55,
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
              interval: (_trendData.length / 5).ceilToDouble(),
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx >= 0 && idx < _trendData.length) {
                  final date = _trendData[idx].date;
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      date.substring(5),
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
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF2E7D32).withOpacity(0.3),
                  const Color(0xFF2E7D32).withOpacity(0.0),
                ],
              ),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                final idx = spot.x.toInt();
                final date =
                    idx < _trendData.length ? _trendData[idx].date : '';
                return LineTooltipItem(
                  '₹${spot.y.toStringAsFixed(0)}\n$date',
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }
}
