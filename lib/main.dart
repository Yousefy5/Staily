import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'routes/app_routes.dart';
import 'theme/app_theme.dart';
class StailyRoot extends StatelessWidget {
  const StailyRoot({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: const <Provider<dynamic>>[
      ],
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
      themeMode: ThemeMode.system,
      initialRoute: AppRoutes.splash,
      onGenerateRoute: AppRoutes.onGenerateRoute,
      debugShowCheckedModeBanner: false,
    );
  }
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StailyRoot());
}
