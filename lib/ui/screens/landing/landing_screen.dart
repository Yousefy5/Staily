import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:staily_app/ui/routes/app_routes.dart';
import 'package:staily_app/ui/theme/app_colors.dart';
import 'package:staily_app/ui/theme/app_spacing.dart';
import 'package:staily_app/ui/widgets/staily_button.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s16,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: AppSpacing.s12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: colors.primary,
                                    borderRadius: BorderRadius.circular(
                                      AppSpacing.s8,
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.checkroom,
                                    size: 18,
                                    color: colors.onPrimary,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.s8),
                                Text(
                                  'Staily',
                                  style: theme.textTheme.titleLarge,
                                ),
                              ],
                            ),
                            TextButton(
                              onPressed: () => Navigator.pushNamed(
                                context,
                                AppRoutes.login,
                              ),
                              child: const Text('Log in'),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.s16),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppSpacing.s16),
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(AppSpacing.s24),
                          ),
                          child: Column(
                            children: [
                              const Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  _HeroTile(asset: 'assets/icons/Tile/Top.svg'),
                                  _HeroTile(
                                    asset: 'assets/icons/Tile/Bottom.svg',
                                  ),
                                  _HeroTile(
                                    asset: 'assets/icons/Tile/Shoes.svg',
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.s12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.s12,
                                  vertical: AppSpacing.s8,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.primary,
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.s20,
                                  ),
                                ),
                                child: Text(
                                  'Matched for 24°C',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: colors.onPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s20),
                        Text(
                          'Your wardrobe,\nperfectly matched.',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s12),
                        Text(
                          'Add your clothes once. Get outfits that fit the '
                          'weather, the occasion and your style.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const Spacer(),
                        const SizedBox(height: AppSpacing.s24),
                        PrimaryButton(
                          label: 'Get started',
                          onPressed: () =>
                              Navigator.pushNamed(context, AppRoutes.signup),
                        ),
                        const SizedBox(height: AppSpacing.s12),
                        AppOutlineButton(
                          label: 'I already have an account',
                          onPressed: () =>
                              Navigator.pushNamed(context, AppRoutes.login),
                        ),
                        const SizedBox(height: AppSpacing.s8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            TextButton(
                              onPressed: () => Navigator.pushNamed(
                                context,
                                AppRoutes.about,
                              ),
                              child: const Text('About'),
                            ),
                            TextButton(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Contact: support@staily.app',
                                    ),
                                  ),
                                );
                              },
                              child: const Text('Contact'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _HeroTile extends StatelessWidget {
  final String asset;

  const _HeroTile({required this.asset});

  static const double _size = 88;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _size,
      height: _size,
      decoration: BoxDecoration(
        color: AppColors.onDarkOverlay,
        borderRadius: BorderRadius.circular(AppSpacing.s16),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.s16),
        child: OverflowBox(
          maxWidth: _size * 1.9,
          maxHeight: _size * 1.9 * 226 / 169,
          alignment: const Alignment(0, -0.28),
          child: SvgPicture.asset(
            asset,
            width: _size * 1.9,
            fit: BoxFit.fitWidth,
          ),
        ),
      ),
    );
  }
}
