import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:staily_app/logic/providers/connectivity_provider.dart';
import 'package:staily_app/ui/theme/app_spacing.dart';

/// Puts a "no connection" strip above every screen while the phone is offline.
/// The screens underneath keep showing their saved data.
class OfflineBanner extends StatelessWidget {
  final Widget child;

  const OfflineBanner({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final offline = context.watch<ConnectivityProvider>().isOffline;
    final colors = Theme.of(context).colorScheme;

    // The tree keeps the same shape online and offline, so the screens (and
    // whatever the user typed in them) are not rebuilt from scratch.
    return Column(
      children: [
        if (offline)
          Material(
            key: const ValueKey('offline-banner'),
            color: colors.errorContainer,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.s8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.wifi_off,
                        size: 18, color: colors.onErrorContainer),
                    const SizedBox(width: AppSpacing.s8),
                    Flexible(
                      child: Text(
                        'No connection. Showing saved data.',
                        style: TextStyle(color: colors.onErrorContainer),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        Expanded(
          key: const ValueKey('offline-content'),
          child: MediaQuery.removePadding(
            context: context,
            removeTop: offline,
            child: child,
          ),
        ),
      ],
    );
  }
}
