# Architecture

Staily's `lib/` folder is split into three layers. Each layer only talks to
the one below it; a screen never reaches past its provider into a
repository or a database directly.

```
lib/
├── main.dart                 entry point: builds the provider tree and the MaterialApp
├── data/                     DATA layer
│   ├── models/                 plain Dart classes: ClothingItem, Outfit, Profile, Trip, ...
│   ├── database/                sqflite setup (tables, migrations, seeding) - TODO, not built yet
│   └── repositories/            AppRepository (interface) + its implementation(s)
├── logic/                    LOGIC layer
│   ├── providers/               ChangeNotifier classes: ClosetProvider, OutfitProvider, ThemeProvider, ...
│   └── services/                 non-provider logic (e.g. auth) - TODO, not built yet
└── ui/                        UI layer
    ├── screens/                  one subfolder per screen
    ├── widgets/                   shared widgets reused across screens
    ├── theme/                      AppColors, AppTheme, text styles, spacing, radius
    └── routes/                     AppRoutes: route names + onGenerateRoute
```

## What belongs in each layer

**data/** is the only layer that knows where information actually comes
from. `models/` describes the shape of that information. `repositories/`
hides *how* it's fetched or saved behind `AppRepository`, an abstract
class with one method per thing the app needs (`getClothingItems`,
`getOutfits`, `addClothingItem`, ...). `database/` is where the sqflite
tables, keys, migrations and seed data will live once they're built;
nothing above `data/` should import `sqflite` directly.

**logic/** holds state and behaviour that isn't tied to one screen.
Providers are `ChangeNotifier`s that hold a slice of app state (the
closet, the generated outfit, the theme) and call into `AppRepository`
to read or write it. `services/` is reserved for logic that isn't a
provider, such as an auth service.

**ui/** is everything the user sees. Screens read state from providers
with `context.watch<T>()` / `context.read<T>()` and never call a
repository or touch `sqflite` themselves. `widgets/` holds pieces reused
by more than one screen (buttons, cards, tiles, the bottom nav, the
loading/empty/error `StateView`). `theme/` is the single source of
colors, text styles, spacing and radius - screens should not hardcode a
`Color(0x...)` or a raw `Colors.*` value; add a token to `AppColors` (or
a `ThemeExtension` in `app_theme.dart` for a derived surface) instead.
`routes/` maps a route name to the screen that handles it.

## Flow: screen -> provider -> repository -> database

```
ClosetScreen                  (ui/screens)
   -> context.watch<ClosetProvider>()
ClosetProvider                (logic/providers)
   -> repository.getClothingItems()
AppRepository                 (data/repositories, interface)
   -> MockAppRepository            today: in-memory list
   -> SqfliteAppRepository         tomorrow: reads data/database/
data/database/                 (sqflite tables, once built)
```

A provider never imports a screen, and a screen never imports
`data/repositories` or `data/database` directly - it only sees the
provider. Swapping `MockAppRepository` for a real sqflite-backed
repository is a one-line change in `main.dart` (see below); nothing in
`logic/` or `ui/` has to change, because both talk to the same
`AppRepository` interface.

## Where a new screen plugs in

1. Add the screen under `ui/screens/<name>/<name>_screen.dart`. Build it
   with the shared widgets from `ui/widgets/` and colors/text styles
   from `ui/theme/` - no new hardcoded colors.
2. If it needs state, add a `ChangeNotifier` under `logic/providers/`
   that depends on `AppRepository`, not on a concrete repository class.
3. If it needs data `AppRepository` doesn't expose yet, add a method to
   the `AppRepository` interface in `data/repositories/app_repository.dart`
   and implement it in every class that implements that interface.
4. Register a route name and a `case` in
   `ui/routes/app_routes.dart`.
5. Wire the provider into the `MultiProvider` list in `main.dart`
   (repository providers first, then `ChangeNotifierProvider`s, then
   `MaterialApp` - see `StailyRoot` in `main.dart`).

## Current state

`data/repositories/mock_app_repository.dart` is a temporary in-memory
stand-in for `AppRepository`. Once the real sqflite database
(`data/database/`) and its repository implementation land, swap the
`MockAppRepository()` passed into `StailyRoot` in `main.dart` for the
real one - that is the only place that needs to change.
