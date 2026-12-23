import 'package:flutter/material.dart';

import 'package:staily_app/ui/theme/app_spacing.dart';

/// Red error line shown above the button on the auth screens.
class AuthError extends StatelessWidget {
  final String? message;

  const AuthError(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    if (message == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s12),
      child: Text(
        message!,
        key: const ValueKey('auth-error'),
        style:
            theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
      ),
    );
  }
}
