# St(AI)ly

Wardrobe app built with Flutter. Add your clothes once, and St(AI)ly builds outfits for you, even from a single piece, using the weather, the occasion and your style.

**Mobile Application Training (CIT3200) · Group 9**
Arab Academy for Science, Technology and Maritime Transport, College of Computing and Information Technology
Supervised by Bishoy Mark ElMalah

> **Project status:** Phase 2 runs on `MockAppRepository` with bundled sample data. Changes are held in memory. There is no backend, no database and no connected AI service, so login, signup and "Can I wear it?" are UI only.

## Features

- Digital closet: add, browse, filter and search your clothing items
- Outfit generator: pick an occasion, style and weather, then generate, regenerate, save and favorite outfits
- Style this item: three looks built around one piece
- Can I wear it?: pick a photo and get a buy-or-skip answer
- Travel packing: a packing list built from the trip length and activities
- Wardrobe analytics: most worn and forgotten items
- Accessories that match an outfit
- Light and dark mode

## Screens

21 screens, all reachable from `lib/routes/app_routes.dart`.

| # | Screen | Route | File |
|---|--------|-------|------|
| 1 | Splash | `/splash` | `lib/screens/splash/splash_screen.dart` |
| 2 | Landing | `/landing` | `lib/screens/landing/landing_screen.dart` |
| 3 | Login | `/login` | `lib/screens/login/login_screen.dart` |
| 4 | Sign up | `/signup` | `lib/screens/signup/signup_screen.dart` |
| 5 | Forgot password | `/forgot-password` | `lib/screens/forgot_password/forgot_password_screen.dart` |
| 6 | Home | `/home` | `lib/screens/home/home_screen.dart` |
| 7 | Closet | `/closet` | `lib/screens/closet/closet_screen.dart` |
| 8 | Add item | `/add-item` | `lib/screens/add_item/add_item_screen.dart` |
| 9 | Item details | `/item-details` | `lib/screens/item_details/item_details_screen.dart` |
| 10 | Style this item | `/style-item` | `lib/screens/style_item/style_item_screen.dart` |
| 11 | Generator | `/generator` | `lib/screens/generator/generator_screen.dart` |
| 12 | Outfit result | `/outfit-result` | `lib/screens/generator/outfit_result_screen.dart` |
| 13 | Accessories | `/accessories` | `lib/screens/accessories/accessories_screen.dart` |
| 14 | Saved | `/saved` | `lib/screens/saved/saved_screen.dart` |
| 15 | Can I wear it? | `/can-i-wear-it` | `lib/screens/can_i_wear_it/can_i_wear_it_screen.dart` |
| 16 | Travel packing | `/travel-packing` | `lib/screens/travel_packing/travel_packing_screen.dart` |
| 17 | Packing list | `/packing-list` | `lib/screens/packing_list/packing_list_screen.dart` |
| 18 | Wardrobe analytics | `/analytics` | `lib/screens/analytics/analytics_screen.dart` |
| 19 | Profile | `/profile` | `lib/screens/profile/profile_screen.dart` |
| 20 | Settings | `/settings` | `lib/screens/settings/settings_screen.dart` |
| 21 | About | `/about` | `lib/screens/about/about_screen.dart` |

## Project structure

```
assets/
  fonts/       Poppins font files
  icons/       app icons
  images/      clothing and other app images
  logo/        app logo
lib/
  data/        repository interface, mock repository, clothing catalog
  models/      clothing, outfit, profile and trip models
  providers/   provider-based app state
  routes/      named route definitions
  screens/     app screens
  theme/       colors, typography, spacing and themes
  widgets/     reusable UI components
```

## Tech stack

- Flutter and Dart (Material 3)
- State management: `provider`
- Navigation: named routes in `lib/routes/app_routes.dart`
- SVG assets: `flutter_svg`
- Font: Poppins

## Requirements

- Flutter SDK 3.13.0 or newer
- Dart SDK 3.2.0 or newer
- An Android emulator, an iOS simulator or a connected device

## Run locally

```bash
flutter doctor
flutter pub get
flutter run
```

To pick a specific device:

```bash
flutter devices
flutter run -d <device-id>
```


## Team

| # | Name | Student ID | Tasks |
|---|------|------------|-------|
| 1 | Yousef Sayed Ahmed | 231008564 | Project setup and GitHub repo, theme, routes, common widgets, bottom navigation, state management, final navigation |
| 2 | Yassa Faheem Alfy | 241008619 | Models, dummy data and repository; Generator and Outfit result screens; form validation and feedback; emulator testing |
| 3 | Yosr Elnoby Mohamed | 241008634 | Closet, Add item, Item details and Style this item screens; dark mode |
| 4 | Lamar Mohamed Salama | 241008525 | Can I wear it?, Travel packing and Wardrobe analytics screens; code cleanup |
| 5 | Losanda Bahaa Zakaria | 241009105 | Home, Saved and Settings screens; animations |
| 6 | Abdallah Mohamed Mahmoud | 241008771 | Login, Accessories and Splash screens; app icon; final zip |
| 7 | Shahd Madeeh Abdelzaher | 241009119 | Landing, Sign up and Forgot password screens; demo video |
| 8 | Manar Omar Mahmoud | 241008886 | About and Profile screens; documentation sections 1.1 and 1.4 |
| 9 | Heba Osman Saied | 241008640 | Packing list screen; loading, empty and error states; README; documentation section 1.2 |
| 10 | Sandy Sameh Latif | 241008681 | Assets (font, logo, icon, placeholders); documentation section 1.3; final PDF |

