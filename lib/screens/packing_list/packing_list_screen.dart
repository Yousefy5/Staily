import 'package:flutter/material.dart';

import '../../models/packing_item.dart';
import '../../models/trip.dart';

class PackingListScreen extends StatelessWidget {
  final Trip trip;
  final List<PackingItem> items;

  const PackingListScreen({
    super.key,
    required this.trip,
    required this.items,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Packing List')),
        body: const Center(child: Text('Packing List — in progress')),
      );
}
