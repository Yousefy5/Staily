import 'package:flutter/material.dart';

import '../../models/outfit.dart';

class AccessoriesScreen extends StatelessWidget {
  final Outfit outfit;

  const AccessoriesScreen({super.key, required this.outfit});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Accessories')),
        body: const Center(child: Text('Accessories — in progress')),
      );
}
