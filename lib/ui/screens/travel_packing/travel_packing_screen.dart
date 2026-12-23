import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:staily_app/data/models/trip.dart';
import 'package:staily_app/logic/providers/packing_provider.dart';
import 'package:staily_app/ui/routes/app_routes.dart';

class TravelPackingScreen extends StatefulWidget {
  const TravelPackingScreen({super.key});

  @override
  State<TravelPackingScreen> createState() => _TravelPackingScreenState();
}

class _TravelPackingScreenState extends State<TravelPackingScreen> {
  static const _activities = ['beach', 'walk', 'cafe', 'shopping', 'sightseeing', 'dinner', 'hiking'];
  static const _weathers = ['Sunny', 'Hot', 'Cold', 'Cloudy', 'Cool', 'Clear', 'Rainy'];

  final _formKey = GlobalKey<FormState>();
  final _destinationController = TextEditingController();
  final _daysController = TextEditingController();
  final Set<String> _selectedActivities = {};
  String? _weather;

  @override
  void dispose() {
    _destinationController.dispose();
    _daysController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedActivities.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose at least one activity')),
      );
      return;
    }
    final trip = Trip(
      id: 'trip-${DateTime.now().millisecondsSinceEpoch}',
      destination: _destinationController.text.trim(),
      days: int.parse(_daysController.text.trim()),
      activities: _selectedActivities.toList(),
      weather: _weather ?? '',
    );
    final items = context.read<PackingProvider>().generatePackingList(trip);
    Navigator.of(context).pushNamed(
      AppRoutes.packingList,
      arguments: {'trip': trip, 'items': items},
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Travel Packing')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _destinationController,
                decoration: const InputDecoration(
                  labelText: 'Destination',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter a destination' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _daysController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Number of days',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  final n = int.tryParse((v ?? '').trim());
                  if (n == null || n < 1 || n > 60) return 'Enter days from 1 to 60';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _weather,
                decoration: const InputDecoration(
                  labelText: 'Weather (optional)',
                  border: OutlineInputBorder(),
                ),
                items: _weathers
                    .map((w) => DropdownMenuItem(value: w, child: Text(w)))
                    .toList(),
                onChanged: (v) => setState(() => _weather = v),
              ),
              const SizedBox(height: 16),
              const Text('Activities'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _activities
                    .map((a) => FilterChip(
                          label: Text(a),
                          selected: _selectedActivities.contains(a),
                          onSelected: (on) => setState(() {
                            on ? _selectedActivities.add(a) : _selectedActivities.remove(a);
                          }),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submit,
                  child: const Text('Generate packing list'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}