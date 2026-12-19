import 'package:flutter/material.dart';

import 'package:staily_app/data/models/outfit.dart';

class OutfitResultScreen extends StatelessWidget {
  final Outfit outfit;

  const OutfitResultScreen({super.key, required this.outfit});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Outfit Result')),
        body: const Center(child: Text('Outfit Result — in progress')),
      );
}
