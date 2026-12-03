import 'package:flutter/material.dart';

import '../about/about_screen.dart';

/// Global theme state. اربطه في main.dart (شوف الشرح) عشان تبديل Light/Dark يشتغل.
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

const Color _brown = Color(0xFFB5643C);

class _Pal {
  final Color bg, card, track, text, subText, border;
  const _Pal(this.bg, this.card, this.track, this.text, this.subText, this.border);

  static const light = _Pal(Color(0xFFEDE8DC), Color(0xFFF6F3EC),
      Color(0xFFDCD3BF), Color(0xFF1B1A17), Color(0xFF6B665C), Color(0xFFDDD6C6));
  static const dark = _Pal(Color(0xFF1E1B18), Color(0xFF2A2622),
      Color(0xFF3A342E), Color(0xFFF2EEE6), Color(0xFFA39D90), Color(0xFF3A342E));

  static _Pal of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final c = _Pal.of(context);

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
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
                            decoration: BoxDecoration(
                                color: c.track, shape: BoxShape.circle),
                            child: Icon(Icons.person_outline,
                                size: 48, color: c.text),
                          ),
                          const SizedBox(height: 16),
                          Text('Your name',
                              style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: c.text)),
                          const SizedBox(height: 4),
                          Text('you@email.com',
                              style: TextStyle(fontSize: 14, color: c.subText)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text('Appearance',
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: c.text)),
                    const SizedBox(height: 10),
                    const _ThemeSwitch(),
                    const SizedBox(height: 16),
                    _Tile(title: 'Language', trailingText: 'English', onTap: () {}),
                    _Tile(title: 'Edit profile', onTap: () {}),
                    _Tile(title: 'Wardrobe analytics', onTap: () {}),
                    _Tile(title: 'Travel packing', onTap: () {}),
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
                        onPressed: () {},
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
            const _BottomNav(currentIndex: 4),
          ],
        ),
      ),
    );
  }
}

class _ThemeSwitch extends StatelessWidget {
  const _ThemeSwitch();

  @override
  Widget build(BuildContext context) {
    final c = _Pal.of(context);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    Widget segment(String label, bool selected, ThemeMode mode) {
      return Expanded(
        child: GestureDetector(
          onTap: () => themeNotifier.value = mode,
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
  final String? trailingText;
  final VoidCallback onTap;

  const _Tile({required this.title, this.trailingText, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = _Pal.of(context);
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
                if (trailingText != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Text(trailingText!,
                        style: TextStyle(fontSize: 14, color: c.subText)),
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

class _BottomNav extends StatelessWidget {
  final int currentIndex;
  const _BottomNav({required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    final c = _Pal.of(context);
    final List<IconData> icons = [
      Icons.home_outlined,
      Icons.checkroom_outlined,
      Icons.auto_awesome_outlined,
      Icons.favorite_border,
      Icons.person_outline,
    ];
    final List<String> labels = ['Home', 'Closet', 'Generate', 'Saved', 'Me'];

    return Container(
      decoration: BoxDecoration(
        color: c.bg,
        border: Border(top: BorderSide(color: c.border)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: List.generate(icons.length, (i) {
          final bool selected = i == currentIndex;
          final Color color = selected ? _brown : c.text;
          return Expanded(
            child: InkWell(
              onTap: () {},
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 3,
                    width: 24,
                    margin: const EdgeInsets.only(bottom: 6),
                    decoration: BoxDecoration(
                      color: selected ? _brown : Colors.transparent,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Icon(icons[i], color: color, size: 26),
                  const SizedBox(height: 4),
                  Text(labels[i],
                      style: TextStyle(
                          fontSize: 11,
                          color: color,
                          fontWeight:
                              selected ? FontWeight.w600 : FontWeight.w400)),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}