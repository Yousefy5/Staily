import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:staily_app/data/models/packing_item.dart';
import 'package:staily_app/data/models/trip.dart';
import 'package:staily_app/logic/providers/packing_provider.dart';
import 'package:staily_app/logic/services/error_handler.dart';
import 'package:staily_app/ui/theme/app_radius.dart';
import 'package:staily_app/ui/theme/app_spacing.dart';
import 'package:staily_app/ui/widgets/nav_header.dart';
import 'package:staily_app/ui/widgets/staily_button.dart';
import 'package:staily_app/ui/widgets/state_view.dart';

/// Categories offered when adding an item, besides the ones already in the
/// list.
const _defaultCategories = ['clothes', 'shoes', 'essentials', 'other'];

/// "clothes" -> "Clothes".
String _title(String text) =>
    text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

/// The packing list of one trip.
///
/// The screen only gets the trip id (through [trip]). The items are read
/// from [PackingProvider], which reads the database, so a tick, a new item or
/// a removed item is saved at once and is still there after a restart.
class PackingListScreen extends StatefulWidget {
  final Trip trip;

  const PackingListScreen({super.key, required this.trip});

  @override
  State<PackingListScreen> createState() => _PackingListScreenState();
}

class _PackingListScreenState extends State<PackingListScreen> {
  /// True while a write is running, so a double tap is ignored.
  bool _busy = false;

  /// Groups the items by category, keeping the original order.
  Map<String, List<PackingItem>> _byCategory(List<PackingItem> items) {
    final map = <String, List<PackingItem>>{};
    for (final item in items) {
      map.putIfAbsent(item.category, () => []).add(item);
    }
    return map;
  }

  /// Runs a database write. A failure shows a friendly message, not a crash.
  Future<void> _write(Future<void> Function() action) async {
    if (_busy) return;
    _busy = true;
    await runSafely(action, onError: _showMessage);
    _busy = false;
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _toggle(PackingItem item, bool? value) {
    final packing = context.read<PackingProvider>();
    return _write(() => packing.setItemChecked(item.id, value ?? false));
  }

  Future<void> _remove(PackingItem item) {
    final packing = context.read<PackingProvider>();
    return _write(() => packing.removeItem(item.id));
  }

  Future<void> _addItem(List<PackingItem> items) async {
    final packing = context.read<PackingProvider>();
    final categories = {
      ...items.map((i) => i.category),
      ..._defaultCategories,
    }.toList();
    final result = await showDialog<({String name, String category})>(
      context: context,
      builder: (_) => _AddItemDialog(categories: categories),
    );
    if (result == null) return;
    await _write(() => packing.addItem(
          tripId: widget.trip.id,
          name: result.name,
          category: result.category,
        ));
  }

  void _saveList(int packed, int total) {
    // Every change is already saved, so this only confirms it.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Packing list saved ($packed of $total packed)')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trip = context.watch<PackingProvider>().tripById(widget.trip.id);
    final items = trip?.packingList ?? const <PackingItem>[];
    final packed = items.where((i) => i.isChecked).length;

    final ViewStatus status;
    if (trip == null) {
      status = ViewStatus.error;
    } else if (items.isEmpty) {
      status = ViewStatus.empty;
    } else {
      status = ViewStatus.content;
    }

    return Scaffold(
      appBar: const NavHeader(title: 'Packing list'),
      body: StateView(
        status: status,
        emptyIcon: Icons.luggage_outlined,
        emptyTitle: 'Nothing to pack yet',
        emptyMessage: 'Add the first item to start your packing list.',
        emptyActionLabel: 'Add an item',
        onEmptyAction: () => _addItem(items),
        errorMessage: 'This trip could not be found. It may have been deleted.',
        child: trip == null
            ? const SizedBox.shrink()
            : Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(AppSpacing.s16),
                      children: [
                        _TripSummary(
                          trip: trip,
                          packed: packed,
                          total: items.length,
                        ),
                        for (final entry in _byCategory(items).entries) ...[
                          const SizedBox(height: AppSpacing.s24),
                          _CategorySection(
                            category: entry.key,
                            items: entry.value,
                            onToggle: _toggle,
                            onRemove: _remove,
                          ),
                        ],
                      ],
                    ),
                  ),
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.s16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppOutlineButton(
                            label: 'Add item',
                            onPressed: () => _addItem(items),
                          ),
                          const SizedBox(height: AppSpacing.s8),
                          PrimaryButton(
                            label: 'Save list',
                            onPressed: () => _saveList(packed, items.length),
                          ),
                        ],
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
  final void Function(PackingItem item) onRemove;

  const _CategorySection({
    required this.category,
    required this.items,
    required this.onToggle,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_title(category), style: theme.textTheme.titleMedium),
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
                    secondary: IconButton(
                      tooltip: 'Remove ${item.name}',
                      icon: Icon(
                        Icons.delete_outline,
                        color: colors.onSurfaceVariant,
                      ),
                      onPressed: () => onRemove(item),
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

/// Asks for the name and the category of a new item.
class _AddItemDialog extends StatefulWidget {
  final List<String> categories;

  const _AddItemDialog({required this.categories});

  @override
  State<_AddItemDialog> createState() => _AddItemDialogState();
}

class _AddItemDialogState extends State<_AddItemDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  late String _category = widget.categories.first;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      (name: _nameController.text.trim(), category: _category),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add an item'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Item name'),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Enter an item name'
                  : null,
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: AppSpacing.s16),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: [
                for (final category in widget.categories)
                  DropdownMenuItem(
                    value: category,
                    child: Text(_title(category)),
                  ),
              ],
              onChanged: (value) =>
                  setState(() => _category = value ?? _category),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(onPressed: _submit, child: const Text('Add')),
      ],
    );
  }
}
