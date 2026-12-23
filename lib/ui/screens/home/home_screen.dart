import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:staily_app/data/models/clothing_item.dart';
import 'package:staily_app/data/models/outfit.dart';
import 'package:staily_app/logic/providers/closet_provider.dart';
import 'package:staily_app/logic/providers/outfit_provider.dart';
import 'package:staily_app/ui/routes/app_routes.dart';
import 'package:staily_app/ui/theme/app_radius.dart';
import 'package:staily_app/ui/theme/app_spacing.dart';
import 'package:staily_app/ui/widgets/outfit_helpers.dart';
import 'package:staily_app/ui/widgets/outfit_pieces_row.dart';
import 'package:staily_app/ui/widgets/staily_button.dart';
import 'package:staily_app/ui/widgets/staily_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Show an outfit right away if none has been generated yet.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (context.read<OutfitProvider>().currentOutfit == null) {
        _generate(showError: false);
      }
    });
  }

  void _generate({bool showError = true}) {
    try {
      context.read<OutfitProvider>().generateOutfit();
    } on StateError {
      if (showError && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No outfits available yet.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final outfitProvider = context.watch<OutfitProvider>();
    final outfit = outfitProvider.currentOutfit;
    final savedIds = outfitProvider.savedOutfits.map((o) => o.id).toSet();
    final closet = context.watch<ClosetProvider>().items;
    final pieces = outfit == null
        ? <ClothingItem>[]
        : OutfitHelpers.resolvePieces(outfit, closet);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s20,
            AppSpacing.s16,
            AppSpacing.s20,
            AppSpacing.s24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Header(
                weather: OutfitHelpers.shortWeather(outfit?.weather ?? ''),
              ),
              const SizedBox(height: AppSpacing.s20),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _OutfitCard(
                  key: ValueKey(outfit?.id),
                  outfit: outfit,
                  pieces: pieces,
                  isSaved: outfit != null &&
                      (outfit.isSaved || savedIds.contains(outfit.id)),
                  onGenerate: () => _generate(),
                ),
              ),
              const SizedBox(height: AppSpacing.s16),
              _Counts(items: closet.length, saved: savedIds.length),
              const SizedBox(height: AppSpacing.s16),
              const _QuickActions(),
              if (closet.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.s20),
                // New items are added at the end of the list.
                _RecentItems(items: closet.reversed.take(3).toList()),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

String _greeting() {
  final hour = DateTime.now().hour;
  if (hour < 12) return 'Good morning';
  if (hour < 17) return 'Good afternoon';
  return 'Good evening';
}

class _Header extends StatelessWidget {
  final String weather;

  const _Header({required this.weather});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _greeting(),
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: colors.onSurfaceVariant),
              ),
              Text('Today\'s outfit', style: theme.textTheme.headlineSmall),
            ],
          ),
        ),
        if (weather.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s12,
              vertical: AppSpacing.s8,
            ),
            decoration: BoxDecoration(
              color: colors.surfaceContainer,
              borderRadius: AppRadius.pill,
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.wb_sunny_outlined, size: 16, color: colors.primary),
                const SizedBox(width: AppSpacing.s4),
                Text(weather, style: theme.textTheme.labelMedium),
              ],
            ),
          ),
      ],
    );
  }
}

class _OutfitCard extends StatelessWidget {
  final Outfit? outfit;
  final List<ClothingItem> pieces;
  final bool isSaved;
  final VoidCallback onGenerate;

  const _OutfitCard({
    super.key,
    required this.outfit,
    required this.pieces,
    required this.isSaved,
    required this.onGenerate,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final current = outfit;

    if (current == null) {
      return StailyCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'No outfit yet. Generate one to get started.',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.s16),
            PrimaryButton(label: 'Generate outfit', onPressed: onGenerate),
          ],
        ),
      );
    }

    final main = pieces.where((i) => !OutfitHelpers.isAccessory(i)).toList();
    final accessories = pieces.where(OutfitHelpers.isAccessory).toList();
    final season = OutfitHelpers.season(pieces);
    final title = [current.occasion, current.style]
        .where((s) => s.trim().isNotEmpty)
        .map(OutfitHelpers.titleCase)
        .join(' · ');

    return StailyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: theme.textTheme.titleSmall)),
              if (season != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s8,
                    vertical: AppSpacing.s4,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest,
                    borderRadius: AppRadius.pill,
                  ),
                  child: Text(season, style: theme.textTheme.labelSmall),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          OutfitPiecesRow(items: main, showLabels: true),
          if (accessories.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s12),
            Text(
              'Accessories',
              style: theme.textTheme.labelMedium
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.s8),
            OutfitPiecesRow(
              items: accessories,
              showLabels: true,
              aspectRatio: 1.5,
            ),
          ],
          const SizedBox(height: AppSpacing.s16),
          Row(
            children: [
              Expanded(
                child: DarkButton(
                  label: isSaved ? 'Saved' : 'Save',
                  onPressed: isSaved
                      ? () {}
                      : () =>
                          context.read<OutfitProvider>().saveOutfit(current.id),
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: AppOutlineButton(
                  label: 'Regenerate',
                  onPressed: onGenerate,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    return GridView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: AppSpacing.s12,
        crossAxisSpacing: AppSpacing.s12,
        mainAxisExtent: MediaQuery.textScalerOf(context).scale(56),
      ),
      children: const [
        _QuickAction(
          icon: Icons.add,
          label: 'Add item',
          route: AppRoutes.addItem,
        ),
        _QuickAction(
          icon: Icons.luggage_outlined,
          label: 'Pack a trip',
          route: AppRoutes.travelPacking,
        ),
        _QuickAction(
          icon: Icons.auto_awesome_outlined,
          label: 'Can I wear it?',
          route: AppRoutes.canIWearIt,
        ),
        _QuickAction(
          icon: Icons.bar_chart,
          label: 'Analytics',
          route: AppRoutes.analytics,
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final String route;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.route,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return StailyCard(
      borderRadius: AppRadius.button,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
      onTap: () => Navigator.of(context).pushNamed(route),
      child: Row(
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class _Counts extends StatelessWidget {
  final int items;
  final int saved;

  const _Counts({required this.items, required this.saved});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget count(int value, String label) => Expanded(
          child: StailyCard(
            child: Column(
              children: [
                Text('$value', style: theme.textTheme.headlineSmall),
                Text(label, style: theme.textTheme.labelMedium),
              ],
            ),
          ),
        );

    return Row(
      children: [
        count(items, 'Items'),
        const SizedBox(width: AppSpacing.s12),
        count(saved, 'Saved outfits'),
      ],
    );
  }
}

class _RecentItems extends StatelessWidget {
  final List<ClothingItem> items;

  const _RecentItems({required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Recent items', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: AppSpacing.s8),
        OutfitPiecesRow(items: items, showLabels: true),
      ],
    );
  }
}
