import 'package:flutter/material.dart';

import 'package:staily_app/ui/screens/closet/closet_screen.dart';
import 'package:staily_app/ui/screens/generator/generator_screen.dart';
import 'package:staily_app/ui/screens/home/home_screen.dart';
import 'package:staily_app/ui/screens/profile/profile_screen.dart';
import 'package:staily_app/ui/screens/saved/saved_screen.dart';
import 'package:staily_app/ui/theme/app_radius.dart';

class MainScaffold extends StatefulWidget {
  static const int homeTab = 0;
  static const int closetTab = 1;
  static const int generateTab = 2;
  static const int savedTab = 3;
  static const int meTab = 4;

  final int initialIndex;

  const MainScaffold({
    super.key,
    this.initialIndex = homeTab,
  });

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  late int _selectedIndex;

  static const List<Widget> _tabs = [
    HomeScreen(),
    ClosetScreen(),
    GeneratorScreen(),
    SavedScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _tabs,
      ),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: colors.surfaceContainer,
          indicatorColor: colors.primary,
          indicatorShape: RoundedRectangleBorder(
            borderRadius: AppRadius.pill,
          ),
          iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>(
            (states) => IconThemeData(
              color: states.contains(WidgetState.selected)
                  ? colors.onPrimary
                  : colors.onSurfaceVariant,
            ),
          ),
          labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>(
            (states) => theme.textTheme.labelSmall?.copyWith(
              color: states.contains(WidgetState.selected)
                  ? colors.primary
                  : colors.onSurfaceVariant,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) {
            setState(() => _selectedIndex = index);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.checkroom_outlined),
              selectedIcon: Icon(Icons.checkroom),
              label: 'Closet',
            ),
            NavigationDestination(
              icon: Icon(Icons.auto_awesome_outlined),
              selectedIcon: Icon(Icons.auto_awesome),
              label: 'Generate',
            ),
            NavigationDestination(
              icon: Icon(Icons.bookmark_outline),
              selectedIcon: Icon(Icons.bookmark),
              label: 'Saved',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Me',
            ),
          ],
        ),
      ),
    );
  }
}
