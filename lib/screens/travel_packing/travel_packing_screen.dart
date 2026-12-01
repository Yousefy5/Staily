import 'package:flutter/material.dart';

class TravelPackingScreen extends StatelessWidget {
  const TravelPackingScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Travel Packing')),
        body: const Center(child: Text('Travel Packing — in progress')),
      );
}
