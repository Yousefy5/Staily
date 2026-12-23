import 'package:flutter/material.dart';

import 'package:staily_app/data/models/clothing_item.dart';
import 'package:staily_app/data/models/outfit.dart';
import 'package:staily_app/data/models/packing_item.dart';
import 'package:staily_app/data/models/trip.dart';
import 'package:staily_app/ui/screens/about/about_screen.dart';
import 'package:staily_app/ui/screens/accessories/accessories_screen.dart';
import 'package:staily_app/ui/screens/add_item/add_item_screen.dart';
import 'package:staily_app/ui/screens/analytics/analytics_screen.dart';
import 'package:staily_app/ui/screens/can_i_wear_it/can_i_wear_it_screen.dart';
import 'package:staily_app/ui/screens/forgot_password/forgot_password_screen.dart';
import 'package:staily_app/ui/screens/item_details/item_details_screen.dart';
import 'package:staily_app/ui/screens/landing/landing_screen.dart';
import 'package:staily_app/ui/screens/login/login_screen.dart';
import 'package:staily_app/ui/screens/generator/outfit_result_screen.dart';
import 'package:staily_app/ui/screens/packing_list/packing_list_screen.dart';
import 'package:staily_app/ui/screens/settings/settings_screen.dart';
import 'package:staily_app/ui/screens/signup/signup_screen.dart';
import 'package:staily_app/ui/screens/splash/splash_screen.dart';
import 'package:staily_app/ui/screens/style_item/style_item_screen.dart';
import 'package:staily_app/ui/screens/travel_packing/travel_packing_screen.dart';
import 'package:staily_app/ui/widgets/bottom_nav.dart';

abstract class AppRoutes {
  static const String splash = '/splash';
  static const String landing = '/landing';
  static const String signup = '/signup';
  static const String login = '/login';
  static const String forgotPassword = '/forgot-password';
  static const String home = '/home';
  static const String closet = '/closet';
  static const String addItem = '/add-item';
  static const String itemDetails = '/item-details';
  static const String styleItem = '/style-item';
  static const String generator = '/generator';
  static const String outfitResult = '/outfit-result';
  static const String canIWearIt = '/can-i-wear-it';
  static const String travelPacking = '/travel-packing';
  static const String packingList = '/packing-list';
  static const String analytics = '/analytics';
  static const String saved = '/saved';
  static const String accessories = '/accessories';
  static const String settings = '/settings';
  static const String about = '/about';
  static const String profile = '/profile';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return _build(const SplashScreen(), settings);
      case AppRoutes.landing:
        return _build(const LandingScreen(), settings);
      case AppRoutes.signup:
        return _build(const SignUpScreen(), settings);
      case AppRoutes.login:
        return _build(const LoginScreen(), settings);
      case AppRoutes.forgotPassword:
        return _build(const ForgotPasswordScreen(), settings);
      case AppRoutes.home:
        return _build(
          const MainScaffold(initialIndex: MainScaffold.homeTab),
          settings,
        );
      case AppRoutes.closet:
        return _build(
          const MainScaffold(initialIndex: MainScaffold.closetTab),
          settings,
        );
      case AppRoutes.addItem:
        // With an item as argument the screen edits it, otherwise it adds one.
        final item = settings.arguments;
        return _build(
          AddItemScreen(item: item is ClothingItem ? item : null),
          settings,
        );
      case AppRoutes.itemDetails:
        if (settings.arguments is! ClothingItem) {
          return _fallback(settings);
        }
        return _build(
          ItemDetailsScreen(item: settings.arguments as ClothingItem),
          settings,
        );
      case AppRoutes.styleItem:
        if (settings.arguments is! ClothingItem) {
          return _fallback(settings);
        }
        return _build(
          StyleItemScreen(item: settings.arguments as ClothingItem),
          settings,
        );
      case AppRoutes.generator:
        return _build(
          const MainScaffold(initialIndex: MainScaffold.generateTab),
          settings,
        );
      case AppRoutes.outfitResult:
        if (settings.arguments is! Outfit) {
          return _fallback(settings);
        }
        return _build(
          OutfitResultScreen(outfit: settings.arguments as Outfit),
          settings,
        );
      case AppRoutes.canIWearIt:
        return _build(const CanIWearItScreen(), settings);
      case AppRoutes.travelPacking:
        return _build(const TravelPackingScreen(), settings);
      case AppRoutes.packingList:
        if (settings.arguments is! Map<String, dynamic>) {
          return _fallback(settings);
        }
        final args = settings.arguments as Map<String, dynamic>;
        if (args['trip'] is! Trip || args['items'] is! List<PackingItem>) {
          return _fallback(settings);
        }
        return _build(
          PackingListScreen(
            trip: args['trip'] as Trip,
            items: args['items'] as List<PackingItem>,
          ),
          settings,
        );
      case AppRoutes.analytics:
        return _build(const AnalyticsScreen(), settings);
      case AppRoutes.saved:
        return _build(
          const MainScaffold(initialIndex: MainScaffold.savedTab),
          settings,
        );
      case AppRoutes.accessories:
        if (settings.arguments is! Outfit) {
          return _fallback(settings);
        }
        return _build(
          AccessoriesScreen(outfit: settings.arguments as Outfit),
          settings,
        );
      case AppRoutes.settings:
        return _build(const SettingsScreen(), settings);
      case AppRoutes.about:
        return _build(const AboutScreen(), settings);
      case AppRoutes.profile:
        return _build(
          const MainScaffold(initialIndex: MainScaffold.meTab),
          settings,
        );
      default:
        return _fallback(settings);
    }
  }

  static MaterialPageRoute<dynamic> _build(
    Widget page,
    RouteSettings settings,
  ) {
    return MaterialPageRoute<dynamic>(
      builder: (_) => page,
      settings: settings,
    );
  }

  static MaterialPageRoute<dynamic> _fallback(RouteSettings settings) {
    return _build(const _RouteFallbackScreen(), settings);
  }
}

class _RouteFallbackScreen extends StatelessWidget {
  const _RouteFallbackScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Page not found')),
      body: const Center(child: Text('This route is unavailable.')),
    );
  }
}
