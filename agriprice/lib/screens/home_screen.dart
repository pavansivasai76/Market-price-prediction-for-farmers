import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../models/crop_price.dart';
import '../widgets/custom_card.dart';
import '../widgets/custom_button.dart';

/// Home screen with greeting, top crops, weather, news, and navigation.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  List<TopCrop> _topCrops = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTopCrops();
  }

  Future<void> _loadTopCrops() async {
    try {
      final crops = await ApiService.getTopCrops();
      if (mounted) {
        setState(() {
          _topCrops = crops;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  String _getCropEmoji(String crop) {
    switch (crop.toLowerCase()) {
      case 'rice':
        return '🌾';
      case 'wheat':
        return '🌿';
      case 'tomato':
        return '🍅';
      case 'onion':
        return '🧅';
      case 'potato':
        return '🥔';
      default:
        return '🌱';
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildHomePage(),
      _buildPredictPage(),
      _buildTrendsPage(),
      _buildProfilePage(),
    ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        indicatorColor: const Color(0xFF2E7D32).withOpacity(0.15),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: Color(0xFF2E7D32)),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.trending_up_outlined),
            selectedIcon: Icon(Icons.trending_up, color: Color(0xFF2E7D32)),
            label: 'Predict',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart, color: Color(0xFF2E7D32)),
            label: 'Trends',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outlined),
            selectedIcon: Icon(Icons.person, color: Color(0xFF2E7D32)),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildHomePage() {
    final auth = Provider.of<AuthService>(context);
    final userName = auth.user?.displayName ?? 'Farmer';

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _loadTopCrops,
        color: const Color(0xFF2E7D32),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_getGreeting()} 👋',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        userName,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1B5E20),
                        ),
                      ),
                    ],
                  ),
                  CircleAvatar(
                    radius: 24,
                    backgroundColor:
                        const Color(0xFF2E7D32).withOpacity(0.1),
                    child: const Icon(
                      Icons.notifications_outlined,
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Quick Action Buttons
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      text: 'Predict Price',
                      icon: Icons.trending_up,
                      onPressed: () =>
                          setState(() => _currentIndex = 1),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomButton(
                      text: 'Market Trends',
                      icon: Icons.bar_chart,
                      isOutlined: true,
                      onPressed: () =>
                          setState(() => _currentIndex = 2),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Top Crop Prices
              const Text(
                'Top Crop Prices Today',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B5E20),
                ),
              ),
              const SizedBox(height: 12),
              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else
                ..._topCrops.map((crop) => CustomCard(
                      onTap: () =>
                          setState(() => _currentIndex = 1),
                      child: Row(
                        children: [
                          Text(
                            _getCropEmoji(crop.crop),
                            style: const TextStyle(fontSize: 32),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  crop.crop[0].toUpperCase() +
                                      crop.crop.substring(1),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  'Average market price',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[500],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '₹${crop.averagePrice.toStringAsFixed(0)}/q',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2E7D32),
                            ),
                          ),
                        ],
                      ),
                    )),

              const SizedBox(height: 24),

              // Weather Card (Mock)
              const Text(
                'Weather Update',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B5E20),
                ),
              ),
              const SizedBox(height: 12),
              GradientCard(
                gradientColors: const [
                  Color(0xFF0288D1),
                  Color(0xFF03A9F4),
                ],
                child: Row(
                  children: [
                    const Icon(Icons.wb_sunny, color: Colors.yellow, size: 48),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '32°C - Sunny',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Humidity: 65% • Wind: 12 km/h',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                          Text(
                            'Good weather for harvesting',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withOpacity(0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // News Section
              const Text(
                'Agricultural News',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B5E20),
                ),
              ),
              const SizedBox(height: 12),
              _buildNewsItem(
                'Government announces new MSP for Rabi crops',
                '2 hours ago',
                Icons.article_outlined,
              ),
              _buildNewsItem(
                'Tomato prices surge 15% in southern markets',
                '5 hours ago',
                Icons.trending_up,
              ),
              _buildNewsItem(
                'New cold storage facility approved for Guntur',
                '1 day ago',
                Icons.warehouse_outlined,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNewsItem(String title, String time, IconData icon) {
    return CustomCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF2E7D32).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF2E7D32)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPredictPage() {
    return const _CropSelectionContent();
  }

  Widget _buildTrendsPage() {
    return const _TrendsRedirect();
  }

  Widget _buildProfilePage() {
    final auth = Provider.of<AuthService>(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            CircleAvatar(
              radius: 50,
              backgroundColor: const Color(0xFF2E7D32).withOpacity(0.1),
              child: const Icon(
                Icons.person,
                size: 50,
                color: Color(0xFF2E7D32),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              auth.user?.displayName ?? 'Farmer',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              auth.user?.email ?? '',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 32),
            CustomCard(
              child: Column(
                children: [
                  _profileTile(Icons.person_outlined, 'Name',
                      auth.user?.displayName ?? 'N/A'),
                  const Divider(),
                  _profileTile(
                      Icons.email_outlined, 'Email', auth.user?.email ?? 'N/A'),
                  const Divider(),
                  _profileTile(
                      Icons.location_on_outlined, 'Location', 'India'),
                ],
              ),
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: 'Sign Out',
              icon: Icons.logout,
              backgroundColor: Colors.red[700],
              onPressed: () async {
                await auth.signOut();
                if (mounted) {
                  Navigator.pushReplacementNamed(context, '/auth');
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _profileTile(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF2E7D32)),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Inline crop selection content for the bottom nav predict tab.
class _CropSelectionContent extends StatefulWidget {
  const _CropSelectionContent();

  @override
  State<_CropSelectionContent> createState() => _CropSelectionContentState();
}

class _CropSelectionContentState extends State<_CropSelectionContent> {
  String _selectedCrop = 'rice';
  String _selectedMarket = 'guntur';
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 7));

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
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Predict Price',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1B5E20),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Select crop, market, and date to predict future prices',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),

            // Crop Selector
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Select Crop',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1B5E20),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _selectedCrop,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                      prefixIcon: const Icon(Icons.grass,
                          color: Color(0xFF2E7D32)),
                    ),
                    items: _crops
                        .map((c) => DropdownMenuItem(
                              value: c['id'],
                              child: Text(c['name']!),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedCrop = v!),
                  ),
                ],
              ),
            ),

            // Market Selector
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Select Market',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1B5E20),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _selectedMarket,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                      prefixIcon: const Icon(Icons.store,
                          color: Color(0xFF2E7D32)),
                    ),
                    items: _markets
                        .map((m) => DropdownMenuItem(
                              value: m['id'],
                              child: Text(m['name']!),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedMarket = v!),
                  ),
                ],
              ),
            ),

            // Date Picker
            CustomCard(
              onTap: () => _pickDate(),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2E7D32).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.calendar_today,
                        color: Color(0xFF2E7D32)),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Prediction Date',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1B5E20),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  const Icon(Icons.chevron_right, color: Colors.grey),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Submit Button
            CustomButton(
              text: 'Get Prediction',
              icon: Icons.auto_graph,
              onPressed: _submitPrediction,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF2E7D32),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _submitPrediction() {
    Navigator.pushNamed(
      context,
      '/prediction',
      arguments: {
        'crop': _selectedCrop,
        'market': _selectedMarket,
        'date':
            '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}',
      },
    );
  }
}

/// Redirects to the trends screen from the bottom nav.
class _TrendsRedirect extends StatelessWidget {
  const _TrendsRedirect();

  @override
  Widget build(BuildContext context) {
    // Inline trends content
    return const _InlineTrendsContent();
  }
}

class _InlineTrendsContent extends StatefulWidget {
  const _InlineTrendsContent();

  @override
  State<_InlineTrendsContent> createState() => _InlineTrendsContentState();
}

class _InlineTrendsContentState extends State<_InlineTrendsContent> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Market Trends',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1B5E20),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'View full trends with charts →',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: 'View Detailed Trends',
              icon: Icons.bar_chart,
              onPressed: () => Navigator.pushNamed(context, '/trends'),
            ),
          ],
        ),
      ),
    );
  }
}
