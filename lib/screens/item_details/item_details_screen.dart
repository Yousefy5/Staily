import 'package:flutter/material.dart';

import '../../models/clothing_item.dart';

class ItemDetailsScreen extends StatelessWidget {
  final ClothingItem item;

  const ItemDetailsScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Item Details')),
        body: const Center(child: Text('Item Details — in progress')),
      );
}
