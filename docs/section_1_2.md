## 1.2 Project structure (lib folder)

All the app code is inside the `lib/` folder, split into three layers:
`data/`, `logic/` and `ui/`. See `docs/ARCHITECTURE.md` for what belongs
in each layer and how they talk to each other.

```
lib/
├── main.dart
├── data/
│   ├── models/
│   │   ├── clothing_item.dart
│   │   ├── outfit.dart
│   │   ├── outfit_piece.dart
│   │   ├── packing_item.dart
│   │   ├── profile.dart
│   │   └── trip.dart
│   ├── database/           (empty - sqflite tables/migrations/seeding, TODO)
│   └── repositories/
│       ├── app_repository.dart
│       └── mock_app_repository.dart
├── logic/
│   ├── providers/
│   │   ├── closet_provider.dart
│   │   ├── outfit_provider.dart
│   │   ├── packing_provider.dart
│   │   ├── profile_provider.dart
│   │   └── theme_provider.dart
│   └── services/           (empty - e.g. an auth service, TODO)
└── ui/
    ├── routes/
    │   └── app_routes.dart
    ├── screens/
    │   ├── about/              about_screen.dart
    │   ├── accessories/        accessories_screen.dart
    │   ├── add_item/           add_item_screen.dart
    │   ├── analytics/          analytics_screen.dart
    │   ├── can_i_wear_it/      can_i_wear_it_screen.dart
    │   ├── closet/             closet_screen.dart
    │   ├── forgot_password/    forgot_password_screen.dart
    │   ├── generator/          generator_screen.dart, outfit_result_screen.dart
    │   ├── home/               home_screen.dart
    │   ├── item_details/       item_details_screen.dart
    │   ├── landing/            landing_screen.dart
    │   ├── login/              login_screen.dart
    │   ├── outfit_result/      outfit_result_screen.dart
    │   ├── packing_list/       packing_list_screen.dart
    │   ├── profile/            profile_screen.dart
    │   ├── saved/              saved_screen.dart
    │   ├── settings/           settings_screen.dart
    │   ├── signup/             signup_screen.dart
    │   ├── splash/             splash_screen.dart
    │   ├── style_item/         style_item_screen.dart
    │   └── travel_packing/     travel_packing_screen.dart
    ├── theme/
    │   ├── app_colors.dart
    │   ├── app_radius.dart
    │   ├── app_spacing.dart
    │   ├── app_text_styles.dart
    │   ├── app_theme.dart
    │   └── app_typography.dart
    └── widgets/
        ├── bottom_nav.dart
        ├── item_card.dart
        ├── nav_header.dart
        ├── outfit_helpers.dart
        ├── outfit_piece_tile.dart
        ├── outfit_pieces_row.dart
        ├── staily_button.dart
        ├── staily_card.dart
        ├── staily_chip.dart
        ├── staily_input.dart
        ├── staily_row.dart
        ├── staily_tile.dart
        └── state_view.dart
```

### What each folder does

| Folder | What it contains |
| --- | --- |
| `main.dart` | The entry point. Loads `SharedPreferences`, builds the provider tree, and the `MaterialApp` (light and dark theme, named routes). |
| `data/models/` | Dart classes that describe the data: `ClothingItem`, `Outfit`, `OutfitPiece`, `PackingItem`, `Profile`, `Trip`. |
| `data/database/` | Not built yet. Where the sqflite tables, migrations and seed data will live. |
| `data/repositories/` | `AppRepository` (interface) and `MockAppRepository` (the current in-memory stand-in). The one place that hands data to the rest of the app. |
| `logic/providers/` | State management with Provider. Each provider keeps one part of the app state and tells the screens when it changes (closet, outfits, packing, profile, theme). |
| `logic/services/` | Not built yet. Non-provider logic, e.g. an auth service. |
| `ui/routes/` | `AppRoutes`: the name of every screen and the `onGenerateRoute` function that opens it. |
| `ui/screens/` | The app screens, one sub-folder per screen. |
| `ui/theme/` | Colors for light and dark mode, text styles, spacing, radius, and `AppTheme` that puts them together (including the `StailyWarmPalette` used by About/Profile). |
| `ui/widgets/` | Reusable widgets used by many screens: buttons, input, chip, item card, tile, row, header, bottom navigation, outfit piece tiles/rows, and `StateView` for the loading, empty and error states. |

### Outside `lib/`

| Folder or file | What it is |
| --- | --- |
| `assets/` | Inter font files, the logo and icon, and placeholder images (declared in `pubspec.yaml`). |
| `pubspec.yaml` | Packages, fonts and assets of the project. |
| `docs/` | The documentation sections, including `ARCHITECTURE.md`. |

> This file replaces the project-structure section of the original
> `section_1_2.md` (kept at the repo root for history) now that `lib/`
> is split into `data/`, `logic/` and `ui/`.
