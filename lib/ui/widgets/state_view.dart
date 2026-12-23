import 'package:flutter/material.dart';

import 'package:staily_app/ui/theme/app_spacing.dart';
import 'package:staily_app/ui/widgets/staily_button.dart';

/// The four things a screen can be showing.
enum ViewStatus { loading, empty, error, content }

/// One reusable widget for the loading, empty and error states.
///
/// Wrap the body of any screen:
///
/// ```dart
/// StateView(
///   status: items.isEmpty ? ViewStatus.empty : ViewStatus.content,
///   emptyTitle: 'No saved outfits yet',
///   emptyMessage: 'Save an outfit and it will show up here.',
///   child: ListView(...),
/// )
/// ```
class StateView extends StatelessWidget {
  final ViewStatus status;
  final Widget child;
  final IconData emptyIcon;
  final String emptyTitle;
  final String? emptyMessage;
  final String? emptyActionLabel;
  final VoidCallback? onEmptyAction;
  final String errorMessage;
  final VoidCallback? onRetry;

  const StateView({
    super.key,
    required this.status,
    required this.child,
    this.emptyIcon = Icons.checkroom_outlined,
    this.emptyTitle = 'Nothing here yet',
    this.emptyMessage,
    this.emptyActionLabel,
    this.onEmptyAction,
    this.errorMessage = 'Something went wrong. Please try again.',
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case ViewStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case ViewStatus.empty:
        return _StateMessage(
          icon: emptyIcon,
          title: emptyTitle,
          message: emptyMessage,
          actionLabel: emptyActionLabel,
          onAction: onEmptyAction,
        );
      case ViewStatus.error:
        return _StateMessage(
          icon: Icons.error_outline,
          title: 'Oops!',
          message: errorMessage,
          actionLabel: onRetry == null ? null : 'Try again',
          onAction: onRetry,
        );
      case ViewStatus.content:
        return child;
    }
  }
}

class _StateMessage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _StateMessage({
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.s32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 44,
              backgroundColor: colors.surfaceContainerHighest,
              child: Icon(icon, size: 36, color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.s20),
            Text(
              title,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            if (message != null) ...[
              const SizedBox(height: AppSpacing.s8),
              Text(
                message!,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: colors.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.s24),
              PrimaryButton(
                label: actionLabel!,
                onPressed: onAction!,
                width: 200,
              ),
            ],
          ],
        ),
      ),
    );
  }
}