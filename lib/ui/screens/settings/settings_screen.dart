import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:staily_app/logic/providers/auth_provider.dart';
import 'package:staily_app/logic/providers/profile_provider.dart';
import 'package:staily_app/logic/providers/settings_provider.dart';
import 'package:staily_app/logic/providers/theme_provider.dart';
import 'package:staily_app/ui/routes/app_routes.dart';
import 'package:staily_app/ui/theme/app_radius.dart';
import 'package:staily_app/ui/theme/app_spacing.dart';
import 'package:staily_app/ui/widgets/staily_card.dart';
import 'package:staily_app/ui/widgets/staily_row.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _logOut(BuildContext context) async {
    final navigator = Navigator.of(context);
    await context.read<AuthProvider>().logout();
    navigator.pushNamedAndRemoveUntil(AppRoutes.landing, (route) => false);
  }

  void _open(BuildContext context, String route) {
    Navigator.of(context).pushNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final profile = context.watch<ProfileProvider>().profile;
    final isDark = context.watch<ThemeProvider>().themeMode == ThemeMode.dark;
    final notifications =
        context.watch<SettingsProvider>().notificationsEnabled;
    // Back arrow only when opened as its own page (/settings), not as a tab.
    final isStandalone =
        ModalRoute.of(context)?.settings.name == AppRoutes.settings;

    final name = profile.name.trim().isEmpty ? 'Your name' : profile.name;
    final email =
        profile.email.trim().isEmpty ? 'you@email.com' : profile.email;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s20,
                  AppSpacing.s16,
                  AppSpacing.s20,
                  AppSpacing.s16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (isStandalone)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: IconButton(
                          onPressed: () => Navigator.of(context).maybePop(),
                          icon: const Icon(Icons.arrow_back),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.s8),
                    Center(child: _Avatar(path: profile.avatarPath)),
                    const SizedBox(height: AppSpacing.s12),
                    Text(
                      name,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge,
                    ),
                    Text(
                      email,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: AppSpacing.s24),
                    Text(
                      'Appearance',
                      style: theme.textTheme.labelMedium
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: AppSpacing.s8),
                    _ThemeToggle(
                      isDark: isDark,
                      onChanged: (dark) =>
                          context.read<ThemeProvider>().setThemeMode(
                                dark ? ThemeMode.dark : ThemeMode.light,
                              ),
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    StailyCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          // No language screen exists yet, so this row has no action.
                          StailyRow(
                            title: 'Language',
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'English',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.s4),
                                const _Chevron(),
                              ],
                            ),
                          ),
                          const _RowDivider(),
                          StailyRow(
                            title: 'Edit profile',
                            trailing: const _Chevron(),
                            onTap: () => _open(context, AppRoutes.profile),
                          ),
                          const _RowDivider(),
                          StailyRow(
                            title: 'Notifications',
                            trailing: Switch(
                              value: notifications,
                              onChanged: context
                                  .read<SettingsProvider>()
                                  .setNotificationsEnabled,
                            ),
                          ),
                          const _RowDivider(),
                          StailyRow(
                            title: 'Wardrobe analytics',
                            trailing: const _Chevron(),
                            onTap: () => _open(context, AppRoutes.analytics),
                          ),
                          const _RowDivider(),
                          StailyRow(
                            title: 'Travel packing',
                            trailing: const _Chevron(),
                            onTap: () =>
                                _open(context, AppRoutes.travelPacking),
                          ),
                          const _RowDivider(),
                          StailyRow(
                            title: 'About',
                            trailing: const _Chevron(),
                            onTap: () => _open(context, AppRoutes.about),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Center(
                      child: TextButton(
                        onPressed: () => _logOut(context),
                        style: TextButton.styleFrom(
                          foregroundColor: colors.onSurfaceVariant,
                        ),
                        child: Text(
                          'Log out',
                          style: theme.textTheme.labelMedium,
                        ),
                      ),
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

class _Avatar extends StatelessWidget {
  final String path;

  const _Avatar({required this.path});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final icon = Icon(
      Icons.person_outline,
      size: 32,
      color: colors.onSurfaceVariant,
    );

    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colors.surfaceContainerHighest,
      ),
      clipBehavior: Clip.antiAlias,
      child: path.isEmpty
          ? icon
          : Image.asset(
              path,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => icon,
            ),
    );
  }
}

class _Chevron extends StatelessWidget {
  const _Chevron();

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.chevron_right,
      size: 20,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
  }
}

class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      color: Theme.of(context).colorScheme.outlineVariant,
    );
  }
}

class _ThemeToggle extends StatelessWidget {
  final bool isDark;
  final ValueChanged<bool> onChanged;

  const _ThemeToggle({required this.isDark, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: AppRadius.button,
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ToggleOption(
              label: 'Light',
              selected: !isDark,
              onTap: () => onChanged(false),
            ),
          ),
          Expanded(
            child: _ToggleOption(
              label: 'Dark',
              selected: isDark,
              onTap: () => onChanged(true),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ToggleOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? colors.surfaceContainerHighest : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.r12),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: selected ? colors.onSurface : colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
