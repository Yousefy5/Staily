import 'package:flutter/material.dart';

import 'package:staily_app/ui/theme/app_spacing.dart';

class AppTile extends StatelessWidget {
  final IconData? leadingIcon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const AppTile({
    super.key,
    this.leadingIcon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListTile(
      leading: leadingIcon == null
          ? null
          : Icon(
              leadingIcon,
              color: theme.colorScheme.onSurfaceVariant,
            ),
      title: Text(title, style: theme.textTheme.titleMedium),
      subtitle: subtitle == null
          ? null
          : Text(subtitle!, style: theme.textTheme.bodyMedium),
      trailing: trailing,
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
      minVerticalPadding: AppSpacing.s8,
    );
  }
}
