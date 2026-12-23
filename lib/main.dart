import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:staily_app/data/database/app_database.dart';
import 'package:staily_app/data/repositories/sqlite_app_repository.dart';
import 'package:staily_app/data/repositories/user_repository.dart';
import 'package:staily_app/data/repositories/app_repository.dart';
import 'package:staily_app/logic/providers/auth_provider.dart';
import 'package:staily_app/logic/providers/closet_provider.dart';
import 'package:staily_app/logic/providers/connectivity_provider.dart';
import 'package:staily_app/logic/providers/outfit_provider.dart';
import 'package:staily_app/logic/providers/packing_provider.dart';
import 'package:staily_app/logic/providers/profile_provider.dart';
import 'package:staily_app/logic/providers/settings_provider.dart';
import 'package:staily_app/logic/providers/theme_provider.dart';
import 'package:staily_app/logic/providers/weather_provider.dart';
import 'package:staily_app/logic/services/auth_service.dart';
import 'package:staily_app/logic/services/error_handler.dart';
import 'package:staily_app/logic/services/image_storage.dart';
import 'package:staily_app/logic/services/weather_service.dart';
import 'package:staily_app/ui/routes/app_routes.dart';
import 'package:staily_app/ui/theme/app_theme.dart';
import 'package:staily_app/ui/widgets/offline_banner.dart';
import 'package:staily_app/ui/widgets/state_view.dart';

class StailyRoot extends StatefulWidget {
  final AppRepository? repository;
  final SharedPreferences prefs;
  final ImageStorage? imageStorage;
  final AuthService authService;
  final WeatherService? weatherService;
  final Connectivity? connectivity;

  const StailyRoot({
    super.key,
    this.repository,
    this.imageStorage,
    this.weatherService,
    this.connectivity,
    required this.prefs,
    required this.authService,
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
        Provider<ImageStorage?>.value(value: widget.imageStorage),

        // Then the ChangeNotifier providers that read from them.
        ChangeNotifierProvider<ThemeProvider>(
          create: (_) => ThemeProvider(widget.prefs),
        ),
        ChangeNotifierProvider<SettingsProvider>(
          create: (_) => SettingsProvider(widget.prefs),
        ),
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(widget.authService),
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
        ChangeNotifierProvider<WeatherProvider>(
          create: (_) => WeatherProvider(
            widget.weatherService ?? WeatherService(),
            widget.prefs,
            defaultCity: _repository.getProfile().location,
          ),
        ),
        ChangeNotifierProvider<ConnectivityProvider>(
          create: (_) => ConnectivityProvider(
            changes: widget.connectivity?.onConnectivityChanged,
            check: widget.connectivity?.checkConnectivity,
          ),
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
      builder: (_, child) => OfflineBanner(child: child!),
      debugShowCheckedModeBanner: false,
    );
  }
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StailyBootstrap());
}

/// Shows a loading indicator while the saved data is opened, and a retry
/// button if that fails.
class StailyBootstrap extends StatefulWidget {
  const StailyBootstrap({super.key});

  @override
  State<StailyBootstrap> createState() => _StailyBootstrapState();
}

class _StailyBootstrapState extends State<StailyBootstrap> {
  late Future<Widget> _app = _load();

  Future<Widget> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final database = await AppDatabase.open();
    return StailyRoot(
      prefs: prefs,
      authService: AuthService(UserRepository(database), prefs),
      repository: await SqliteAppRepository.load(database),
      imageStorage: await ImageStorage.create(),
      connectivity: Connectivity(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Widget>(
      future: _app,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done &&
            snapshot.hasData) {
          return snapshot.data!;
        }
        final failed = snapshot.connectionState == ConnectionState.done;
        return MaterialApp(
          theme: AppTheme.light,
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            body: StateView(
              status: failed ? ViewStatus.error : ViewStatus.loading,
              errorMessage: failed ? friendlyMessage(snapshot.error!) : '',
              onRetry: () => setState(() {
                _app = _load();
              }),
              child: const SizedBox.shrink(),
            ),
          ),
        );
      },
    );
  }
}
