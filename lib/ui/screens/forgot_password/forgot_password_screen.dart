import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:staily_app/logic/providers/auth_provider.dart';
import 'package:staily_app/logic/services/error_handler.dart';
import 'package:staily_app/ui/routes/app_routes.dart';
import 'package:staily_app/ui/theme/app_spacing.dart';
import 'package:staily_app/ui/widgets/auth_error.dart';
import 'package:staily_app/ui/widgets/staily_button.dart';
import 'package:staily_app/ui/widgets/staily_input.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Please enter your email';
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(text)) return 'Enter a valid email address';
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Please enter a new password';
    if (value.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  String? _validateConfirm(String? value) {
    if (value == null || value.isEmpty) return 'Please confirm your password';
    if (value != _passwordController.text) return 'Passwords do not match';
    return null;
  }

  Future<void> _submit() async {
    if (_loading || !_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final auth = context.read<AuthProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await auth.resetPassword(_emailController.text, _passwordController.text);
      if (!mounted) return;
      messenger.showSnackBar(const SnackBar(
        content: Text('Password updated. Log in with your new password.'),
      ));
      navigator.pushReplacementNamed(AppRoutes.login);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = friendlyMessage(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const _AuthHeader(title: 'Reset password'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s16,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      const SizedBox(height: AppSpacing.s32),
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerHighest,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.lock_outline,
                          size: 28,
                          color: colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s16),
                      Text(
                        'Forgot your password?',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s8),
                      Text(
                        "Enter your email and choose a new password.",
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s24),
                      AppInput(
                        key: const ValueKey('forgot-email'),
                        label: 'Email',
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        validator: _validateEmail,
                      ),
                      const SizedBox(height: AppSpacing.s12),
                      AppInput(
                        key: const ValueKey('forgot-password'),
                        label: 'New password',
                        controller: _passwordController,
                        obscureText: true,
                        validator: _validatePassword,
                      ),
                      const SizedBox(height: AppSpacing.s12),
                      AppInput(
                        key: const ValueKey('forgot-confirm'),
                        label: 'Confirm new password',
                        controller: _confirmController,
                        obscureText: true,
                        validator: _validateConfirm,
                      ),
                      const SizedBox(height: AppSpacing.s12),
                      AuthError(_error),
                      PrimaryButton(
                        label: 'Reset password',
                        onPressed: _submit,
                        isLoading: _loading,
                      ),
                      const SizedBox(height: AppSpacing.s16),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s16),
              child: InkWell(
                onTap: () => Navigator.pushReplacementNamed(
                  context,
                  AppRoutes.login,
                ),
                child: Text(
                  'Back to log in',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colors.onSurface,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AuthHeader extends StatelessWidget {
  final String title;

  const _AuthHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s16,
        vertical: AppSpacing.s8,
      ),
      child: SizedBox(
        height: 40,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => Navigator.maybePop(context),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.surface,
                    border: Border.all(color: colors.outlineVariant),
                  ),
                  child: Icon(
                    Icons.arrow_back,
                    size: 18,
                    color: colors.onSurface,
                  ),
                ),
              ),
            ),
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
