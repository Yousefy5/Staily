import 'package:flutter/material.dart';

import '../../models/clothing_item.dart';

class StyleItemScreen extends StatelessWidget {
  final ClothingItem item;

  const StyleItemScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Style Item')),
        body: const Center(child: Text('Style Item — in progress')),
      );
}
