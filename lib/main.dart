import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Assuming AppTheme, AppRoutes, and StailyApp are defined elsewhere in the project.
// This file only sets up the top‑level widget tree.

/// The root widget of the application.
///
/// It uses a [MultiProvider] to expose any number of providers to the widget
/// subtree. In React terms, think of it as a combination of a Redux `<Provider>`
/// (for state) and a `<BrowserRouter>` (for routing) – the providers supply the
/// global state, while the [MaterialApp] handles navigation.
class StailyRoot extends StatelessWidget {
  const StailyRoot({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: <Provider<dynamic>>[
        // Add your providers here, e.g. ChangeNotifierProvider(create: (_) => MyModel()),
      ],
      child: const StailyAppWrapper(),
    );
  }
}

/// A thin wrapper that builds the [MaterialApp] with theming and routing.
class StailyAppWrapper extends StatelessWidget {
  const StailyAppWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // The theme definitions are expected to be const constructors in AppTheme.
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      // Initial route is defined by the app's routing table.
      initialRoute: AppRoutes.splash,
      onGenerateRoute: AppRoutes.onGenerateRoute,
      // Debug banner removed for production‑like builds.
      debugShowCheckedModeBanner: false,
    );
  }
}

// The entry point of the app.
void main() {
  // Ensure Flutter bindings are initialized before running the app.
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StailyRoot());
}

