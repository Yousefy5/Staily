import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:staily_app/data/models/outfit.dart';
import 'package:staily_app/logic/providers/closet_provider.dart';
import 'package:staily_app/logic/providers/outfit_provider.dart';
import 'package:staily_app/ui/routes/app_routes.dart';
import 'package:staily_app/ui/theme/app_spacing.dart';
import 'package:staily_app/ui/widgets/item_card.dart';
import 'package:staily_app/ui/widgets/outfit_helpers.dart';
import 'package:staily_app/ui/widgets/outfit_pieces_row.dart';
import 'package:staily_app/ui/widgets/staily_card.dart';
import 'package:staily_app/ui/widgets/staily_chip.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  static const int _outfitsTab = 0;
  static const int _piecesTab = 1;

  int _tab = _outfitsTab;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s20,
                AppSpacing.s16,
                AppSpacing.s20,
                AppSpacing.s12,
              ),
              child: Text('Saved', style: theme.textTheme.headlineSmall),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
              child: Row(
                children: [
                  AppChip(
                    label: 'Outfits',
                    isSelected: _tab == _outfitsTab,
                    onTap: () => setState(() => _tab = _outfitsTab),
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  AppChip(
                    label: 'Pieces',
                    isSelected: _tab == _piecesTab,
                    onTap: () => setState(() => _tab = _piecesTab),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s12),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: _tab == _outfitsTab
                    ? const _SavedOutfits()
                    : const _SavedPieces(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String message;

  const _EmptyState(this.message);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s24),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ),
    );
  }
}

class _SavedOutfits extends StatelessWidget {
  const _SavedOutfits();

  @override
  Widget build(BuildContext context) {
    final outfits = context.watch<OutfitProvider>().savedOutfits;

    if (outfits.isEmpty) {
      return const _EmptyState('No saved outfits yet.');
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s20,
        0,
        AppSpacing.s20,
        AppSpacing.s20,
      ),
      itemCount: outfits.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.s12),
      itemBuilder: (context, index) =>
          _SavedOutfitCard(outfit: outfits[index]),
    );
  }
}

class _SavedOutfitCard extends StatelessWidget {
  final Outfit outfit;

  const _SavedOutfitCard({required this.outfit});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final closet = context.watch<ClosetProvider>().items;
    final pieces = OutfitHelpers.resolvePieces(outfit, closet);
    final subtitle = [
      OutfitHelpers.titleCase(outfit.style),
      OutfitHelpers.season(pieces),
      OutfitHelpers.titleCase(outfit.occasion),
    ].whereType<String>().where((s) => s.isNotEmpty).join(' · ');

    return StailyCard(
      onTap: () => Navigator.of(context)
          .pushNamed(AppRoutes.outfitResult, arguments: outfit),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(outfit.name, style: theme.textTheme.titleMedium),
                    if (subtitle.isNotEmpty)
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: colors.onSurfaceVariant),
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Remove from saved',
                onPressed: () => context
                    .read<OutfitProvider>()
                    .removeSavedOutfit(outfit.id),
                icon: Icon(Icons.bookmark, color: colors.primary),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          OutfitPiecesRow(items: pieces, aspectRatio: 1.3),
        ],
      ),
    );
  }
}

class _SavedPieces extends StatelessWidget {
  const _SavedPieces();

  @override
  Widget build(BuildContext context) {
    final items = context.watch<ClosetProvider>().favoriteItems;

    if (items.isEmpty) {
      return const _EmptyState('No saved pieces yet.');
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        const padding = AppSpacing.s20;
        const gap = AppSpacing.s12;
        final cardWidth = (constraints.maxWidth - padding * 2 - gap) / 2;

        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(padding, 0, padding, padding),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: gap,
            crossAxisSpacing: gap,
            // Square image + text/heart row.
            mainAxisExtent:
                cardWidth + MediaQuery.textScalerOf(context).scale(120),
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return ItemCard(
              item: item,
              onTap: () => Navigator.of(context)
                  .pushNamed(AppRoutes.itemDetails, arguments: item),
              onHeartTap: () =>
                  context.read<ClosetProvider>().toggleFavorite(item.id),
            );
          },
        );
      },
    );
  }
}
