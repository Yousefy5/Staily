import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:staily_app/data/repositories/mock_app_repository.dart';
import 'package:staily_app/data/repositories/app_repository.dart';
import 'package:staily_app/logic/providers/closet_provider.dart';
import 'package:staily_app/logic/providers/outfit_provider.dart';
import 'package:staily_app/logic/providers/packing_provider.dart';
import 'package:staily_app/logic/providers/profile_provider.dart';
import 'package:staily_app/logic/providers/settings_provider.dart';
import 'package:staily_app/logic/providers/theme_provider.dart';
import 'package:staily_app/ui/routes/app_routes.dart';
import 'package:staily_app/ui/theme/app_theme.dart';

class StailyRoot extends StatefulWidget {
  final AppRepository? repository;
  final SharedPreferences prefs;

  const StailyRoot({
    super.key,
    this.repository,
    required this.prefs,
  });

  @override
  State<StailyRoot> createState() => _StailyRootState();
}

class _StailyRootState extends State<StailyRoot> {
  late final AppRepository _repository;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? const EmptyAppRepository();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Repository providers first: everything below depends on these.
        Provider<AppRepository>.value(value: _repository),

        // Then the ChangeNotifier providers that read from them.
        ChangeNotifierProvider<ThemeProvider>(
          create: (_) => ThemeProvider(widget.prefs),
        ),
        ChangeNotifierProvider<SettingsProvider>(
          create: (_) => SettingsProvider(widget.prefs),
        ),
        ChangeNotifierProvider<ClosetProvider>(
          create: (_) => ClosetProvider(repository: _repository),
        ),
        ChangeNotifierProvider<OutfitProvider>(
          create: (_) => OutfitProvider(repository: _repository),
        ),
        ChangeNotifierProvider<PackingProvider>(
          create: (_) => PackingProvider(repository: _repository),
        ),
        ChangeNotifierProvider<ProfileProvider>(
          create: (_) => ProfileProvider(repository: _repository),
        ),
      ],
      // Then MaterialApp, which reads ThemeProvider for themeMode.
      child: const StailyAppWrapper(),
    );
  }
}

class StailyAppWrapper extends StatelessWidget {
  const StailyAppWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: context.watch<ThemeProvider>().themeMode,
      initialRoute: AppRoutes.splash,
      onGenerateRoute: AppRoutes.onGenerateRoute,
      debugShowCheckedModeBanner: false,
    );
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(StailyRoot(repository: MockAppRepository(), prefs: prefs));
}
