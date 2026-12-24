import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:staily_app/ui/screens/about/about_screen.dart';
import 'package:staily_app/logic/providers/auth_provider.dart';
import 'package:staily_app/logic/providers/profile_provider.dart';
import 'package:staily_app/logic/providers/theme_provider.dart';
import 'package:staily_app/ui/routes/app_routes.dart';
import 'package:staily_app/ui/theme/app_theme.dart';
import 'package:staily_app/data/repositories/app_repository.dart';
import 'package:staily_app/logic/providers/closet_provider.dart';
import 'package:staily_app/ui/screens/profile/edit_profile_screen.dart';
import 'package:staily_app/ui/widgets/item_image.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = StailyWarmPalette.of(context);
    final profile = context.watch<ProfileProvider>().profile;

    final items = context.watch<ClosetProvider>().items;
    final saved = context.read<AppRepository>().getSavedOutfits().length;

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 108,
                      height: 108,
                      decoration:
                          BoxDecoration(color: c.track, shape: BoxShape.circle),
                      child: ClipOval(
                        child: ItemImage(
                          profile.avatarPath,
                          fallback: Icon(Icons.person_outline,
                              size: 48, color: c.text),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(profile.name,
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: c.text)),
                    const SizedBox(height: 4),
                    Text(profile.email,
                        style: TextStyle(fontSize: 14, color: c.subText)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  '${items.length} items  |  '
                  '${items.where((i) => i.isFavorite).length} favorites  |  '
                  '$saved saved',
                  style: TextStyle(fontSize: 14, color: c.subText),
                ),
              ),
              const SizedBox(height: 24),
              _Tile(
                title: 'Edit profile',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                ),
              ),
              Text('Appearance',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: c.text)),
              const SizedBox(height: 10),
              const _ThemeSwitch(),
              const SizedBox(height: 16),
              _Tile(
                title: 'Wardrobe analytics',
                onTap: () => Navigator.pushNamed(context, AppRoutes.analytics),
              ),
              _Tile(
                title: 'Travel packing',
                onTap: () =>
                    Navigator.pushNamed(context, AppRoutes.travelPacking),
              ),
              _Tile(
                title: 'About',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AboutScreen()),
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: TextButton(
                  onPressed: () async {
                    final navigator = Navigator.of(context);
                    await context.read<AuthProvider>().logout();
                    navigator.pushNamedAndRemoveUntil(
                        AppRoutes.landing, (route) => false);
                  },
                  child: Text('Log out',
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: c.text)),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThemeSwitch extends StatelessWidget {
  const _ThemeSwitch();

  @override
  Widget build(BuildContext context) {
    final c = StailyWarmPalette.of(context);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    Widget segment(String label, bool selected, ThemeMode mode) {
      return Expanded(
        child: GestureDetector(
          onTap: () => context.read<ThemeProvider>().setThemeMode(mode),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? c.card : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(label,
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    color: c.text)),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
          color: c.track, borderRadius: BorderRadius.circular(18)),
      child: Row(children: [
        segment('Light', !isDark, ThemeMode.light),
        segment('Dark', isDark, ThemeMode.dark),
      ]),
    );
  }
}

class _Tile extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const _Tile({required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = StailyWarmPalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: c.card,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: c.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(title,
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: c.text)),
                ),
                Icon(Icons.chevron_right, color: c.text),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
