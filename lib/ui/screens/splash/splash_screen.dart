import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:staily_app/logic/providers/auth_provider.dart';
import 'package:staily_app/logic/services/error_handler.dart';
import 'package:staily_app/ui/routes/app_routes.dart';
import 'package:staily_app/ui/theme/app_colors.dart';
import 'package:staily_app/ui/theme/app_radius.dart';

/// Shows the logo, checks the saved session, then opens Home (logged in)
/// or Landing (logged out).
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  static const routeName = AppRoutes.splash;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final auth = context.read<AuthProvider>();
    final navigator = Navigator.of(context);
    // The logo stays for two seconds while the saved session is checked.
    await Future.wait<void>([
      Future<void>.delayed(const Duration(seconds: 2)),
      runSafely<void>(auth.restoreSession, onError: (_) {}),
    ]);
    if (!mounted) return;
    navigator.pushReplacementNamed(
      auth.isLoggedIn ? AppRoutes.home : AppRoutes.landing,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: cs.surface,
      body: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) => Opacity(
            opacity: value,
            child: Transform.scale(scale: 0.9 + 0.1 * value, child: child),
          ),
          child: Container(
            width: 280,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.cardLight,
              borderRadius: AppRadius.hero,
            ),
            child: Image.asset('assets/logo/logo.png', fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }
}
