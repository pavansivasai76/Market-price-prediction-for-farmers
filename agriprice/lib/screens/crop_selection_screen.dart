import 'package:flutter/material.dart';
import '../widgets/custom_card.dart';
import '../widgets/custom_button.dart';

/// Standalone crop selection screen (accessible via route).
class CropSelectionScreen extends StatefulWidget {
  const CropSelectionScreen({super.key});

  @override
  State<CropSelectionScreen> createState() => _CropSelectionScreenState();
}

class _CropSelectionScreenState extends State<CropSelectionScreen> {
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Crop'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Choose your crop and market',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1B5E20),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'We\'ll predict the price for your selected combination',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),

            // Crop Dropdown
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Crop',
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
                          borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: Colors.grey[50],
                      prefixIcon:
                          const Icon(Icons.grass, color: Color(0xFF2E7D32)),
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

            // Market Dropdown
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Market Location',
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
                          borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: Colors.grey[50],
                      prefixIcon:
                          const Icon(Icons.store, color: Color(0xFF2E7D32)),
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
              onTap: _pickDate,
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
                      Text(
                        '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                        style: TextStyle(
                            fontSize: 14, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                  const Spacer(),
                  const Icon(Icons.chevron_right, color: Colors.grey),
                ],
              ),
            ),
            const SizedBox(height: 32),
            CustomButton(
              text: 'Get Prediction',
              icon: Icons.auto_graph,
              onPressed: _submit,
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
            colorScheme: const ColorScheme.light(primary: Color(0xFF2E7D32)),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  void _submit() {
    Navigator.pushNamed(context, '/prediction', arguments: {
      'crop': _selectedCrop,
      'market': _selectedMarket,
      'date':
          '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}',
    });
  }
}
