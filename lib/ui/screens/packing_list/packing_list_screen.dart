import 'package:flutter/material.dart';

import 'package:staily_app/data/models/packing_item.dart';
import 'package:staily_app/data/models/trip.dart';
import 'package:staily_app/ui/theme/app_radius.dart';
import 'package:staily_app/ui/theme/app_spacing.dart';
import 'package:staily_app/ui/widgets/nav_header.dart';
import 'package:staily_app/ui/widgets/staily_button.dart';
import 'package:staily_app/ui/widgets/state_view.dart';

class PackingListScreen extends StatefulWidget {
  final Trip trip;
  final List<PackingItem> items;

  const PackingListScreen({
    super.key,
    required this.trip,
    required this.items,
  });

  @override
  State<PackingListScreen> createState() => _PackingListScreenState();
}

class _PackingListScreenState extends State<PackingListScreen> {
  int get _packedCount => widget.items.where((i) => i.isChecked).length;

  /// Groups the items by category, keeping the original order.
  Map<String, List<PackingItem>> get _byCategory {
    final map = <String, List<PackingItem>>{};
    for (final item in widget.items) {
      map.putIfAbsent(item.category, () => []).add(item);
    }
    return map;
  }

  void _toggle(PackingItem item, bool? value) {
    setState(() => item.isChecked = value ?? false);
  }

  void _saveList() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Packing list saved ($_packedCount of ${widget.items.length} packed)',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEmpty = widget.items.isEmpty;

    return Scaffold(
      appBar: const NavHeader(title: 'Packing list'),
      body: StateView(
        status: isEmpty ? ViewStatus.empty : ViewStatus.content,
        emptyIcon: Icons.luggage_outlined,
        emptyTitle: 'Nothing to pack yet',
        emptyMessage: 'Go back and fill in your trip to get a packing list.',
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.s16),
                children: [
                  _TripSummary(
                    trip: widget.trip,
                    packed: _packedCount,
                    total: widget.items.length,
                  ),
                  for (final entry in _byCategory.entries) ...[
                    const SizedBox(height: AppSpacing.s24),
                    _CategorySection(
                      category: entry.key,
                      items: entry.value,
                      onToggle: _toggle,
                    ),
                  ],
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.s16),
                child: PrimaryButton(
                  label: 'Save list',
                  onPressed: _saveList,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TripSummary extends StatelessWidget {
  final Trip trip;
  final int packed;
  final int total;

  const _TripSummary({
    required this.trip,
    required this.packed,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final days = '${trip.days} ${trip.days == 1 ? 'day' : 'days'}';

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(trip.destination, style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.s4),
          Text(
            days,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
          if (trip.activities.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s12),
            Wrap(
              spacing: AppSpacing.s8,
              runSpacing: AppSpacing.s8,
              children: [
                for (final activity in trip.activities)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s12,
                      vertical: AppSpacing.s4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest,
                      borderRadius: AppRadius.chip,
                    ),
                    child: Text(activity, style: theme.textTheme.labelMedium),
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.s16),
          ClipRRect(
            borderRadius: AppRadius.pill,
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : packed / total,
              minHeight: 8,
              backgroundColor: colors.surfaceContainerHighest,
            ),
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            '$packed of $total packed',
            style: theme.textTheme.bodySmall
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _CategorySection extends StatelessWidget {
  final String category;
  final List<PackingItem> items;
  final void Function(PackingItem item, bool? value) onToggle;

  const _CategorySection({
    required this.category,
    required this.items,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(category, style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.s8),
        Container(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: AppRadius.card,
            border: Border.all(color: colors.outlineVariant),
          ),
          // Gives the tiles their own surface to paint ripples on.
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              children: [
                for (final item in items)
                  CheckboxListTile(
                    value: item.isChecked,
                    onChanged: (value) => onToggle(item, value),
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(
                      item.name,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        decoration:
                            item.isChecked ? TextDecoration.lineThrough : null,
                        color: item.isChecked ? colors.onSurfaceVariant : null,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
