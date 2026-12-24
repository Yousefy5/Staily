import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:staily_app/data/database/app_database.dart';
import 'package:staily_app/data/repositories/user_repository.dart';
import 'package:staily_app/logic/providers/auth_provider.dart';
import 'package:staily_app/logic/services/auth_service.dart';
import 'package:staily_app/ui/routes/app_routes.dart';
import 'package:staily_app/ui/screens/forgot_password/forgot_password_screen.dart';
import 'package:staily_app/ui/screens/login/login_screen.dart';
import 'package:staily_app/ui/screens/signup/signup_screen.dart';
import 'package:staily_app/ui/screens/splash/splash_screen.dart';
import 'package:staily_app/ui/widgets/staily_button.dart';

void main() {
  late Database db;
  late AuthService service;

  setUpAll(sqfliteFfiInit);
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    db = await AppDatabase.open(
      factory: databaseFactoryFfiNoIsolate,
      path: inMemoryDatabasePath,
      seed: false,
    );
    service = AuthService(UserRepository(db), prefs);
  });
  tearDown(() => db.close());

  Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthProvider(service),
        child: MaterialApp(
          // Home and Landing need the whole provider tree, so tests use a
          // placeholder that just shows the route name.
          onGenerateRoute: (settings) {
            if (settings.name == AppRoutes.home ||
                settings.name == AppRoutes.landing) {
              return MaterialPageRoute(
                settings: settings,
                builder: (_) => Scaffold(body: Text(settings.name!)),
              );
            }
            return AppRoutes.onGenerateRoute(settings);
          },
          home: screen,
        ),
      ),
    );
  }

  Future<void> type(WidgetTester tester, String key, String text) async {
    await tester.enterText(find.byKey(ValueKey(key)), text);
  }

  Future<void> tapText(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  Future<void> createAccount() => service.signUp(
      name: 'Shahd', email: 'shahd@example.com', password: 'secret1');

  group('sign up', () {
    testWidgets('a new account opens Home', (tester) async {
      await pumpScreen(tester, const SignUpScreen());
      await type(tester, 'signup-name', 'Shahd');
      await type(tester, 'signup-email', 'shahd@example.com');
      await type(tester, 'signup-password', 'secret1');
      await type(tester, 'signup-confirm', 'secret1');
      await tapText(tester, 'Sign up');
      expect(find.text(AppRoutes.home), findsOneWidget);
      expect((await service.currentUser())?.email, 'shahd@example.com');
    });

    testWidgets('an email already used shows an error', (tester) async {
      await createAccount();
      await pumpScreen(tester, const SignUpScreen());
      await type(tester, 'signup-name', 'Other');
      await type(tester, 'signup-email', 'SHAHD@example.com');
      await type(tester, 'signup-password', 'secret2');
      await type(tester, 'signup-confirm', 'secret2');
      await tapText(tester, 'Sign up');
      expect(find.text('This email is already used.'), findsOneWidget);
      expect(find.text(AppRoutes.home), findsNothing);
    });

    testWidgets('empty fields show a message under each field', (tester) async {
      await pumpScreen(tester, const SignUpScreen());
      await tapText(tester, 'Sign up');
      expect(find.text('Please enter your full name'), findsOneWidget);
      expect(find.text('Please enter your email'), findsOneWidget);
      expect(find.text('Please enter a password'), findsOneWidget);
      expect(find.text('Please confirm your password'), findsOneWidget);
    });

    testWidgets('different passwords are rejected', (tester) async {
      await pumpScreen(tester, const SignUpScreen());
      await type(tester, 'signup-name', 'Shahd');
      await type(tester, 'signup-email', 'shahd@example.com');
      await type(tester, 'signup-password', 'secret1');
      await type(tester, 'signup-confirm', 'secret2');
      await tapText(tester, 'Sign up');
      expect(find.text('Passwords do not match'), findsOneWidget);
    });
  });

  group('login', () {
    testWidgets('the right password opens Home', (tester) async {
      await createAccount();
      await service.logout();
      await pumpScreen(tester, const LoginScreen());
      await type(tester, 'login-email', 'shahd@example.com');
      await type(tester, 'login-password', 'secret1');
      await tapText(tester, 'Log in');
      expect(find.text(AppRoutes.home), findsOneWidget);
    });

    testWidgets('a wrong password shows an error', (tester) async {
      await createAccount();
      await service.logout();
      await pumpScreen(tester, const LoginScreen());
      await type(tester, 'login-email', 'shahd@example.com');
      await type(tester, 'login-password', 'wrong-one');
      await tapText(tester, 'Log in');
      expect(find.text('Wrong email or password.'), findsOneWidget);
      expect(find.text(AppRoutes.home), findsNothing);
    });

    testWidgets('an unknown email gets the same error', (tester) async {
      await pumpScreen(tester, const LoginScreen());
      await type(tester, 'login-email', 'nobody@example.com');
      await type(tester, 'login-password', 'secret1');
      await tapText(tester, 'Log in');
      expect(find.text('Wrong email or password.'), findsOneWidget);
    });

    testWidgets('empty fields are rejected', (tester) async {
      await pumpScreen(tester, const LoginScreen());
      await tapText(tester, 'Log in');
      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
    });
  });

  group('forgot password', () {
    testWidgets('a new password works at the next login', (tester) async {
      await createAccount();
      await service.logout();
      await pumpScreen(tester, const ForgotPasswordScreen());
      await type(tester, 'forgot-email', 'shahd@example.com');
      await type(tester, 'forgot-password', 'newpass1');
      await type(tester, 'forgot-confirm', 'newpass1');
      // The screen title has the same text, so tap the button itself.
      await tester.tap(find.widgetWithText(PrimaryButton, 'Reset password'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
      final user =
          await service.login(email: 'shahd@example.com', password: 'newpass1');
      expect(user.name, 'Shahd');
    });

    testWidgets('an unknown email shows an error', (tester) async {
      await pumpScreen(tester, const ForgotPasswordScreen());
      await type(tester, 'forgot-email', 'nobody@example.com');
      await type(tester, 'forgot-password', 'newpass1');
      await type(tester, 'forgot-confirm', 'newpass1');
      // The screen title has the same text, so tap the button itself.
      await tester.tap(find.widgetWithText(PrimaryButton, 'Reset password'));
      await tester.pumpAndSettle();
      expect(find.text('No account uses this email.'), findsOneWidget);
    });
  });

  group('splash', () {
    Future<void> waitForSplash(WidgetTester tester) async {
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    }

    testWidgets('logged out goes to Landing', (tester) async {
      await pumpScreen(tester, const SplashScreen());
      await waitForSplash(tester);
      expect(find.text(AppRoutes.landing), findsOneWidget);
    });

    testWidgets('a saved session goes straight to Home', (tester) async {
      await createAccount();
      await pumpScreen(tester, const SplashScreen());
      await waitForSplash(tester);
      expect(find.text(AppRoutes.home), findsOneWidget);
    });
  });
}
