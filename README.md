# Staily

Staily is a Flutter app that organizes your wardrobe. Add your clothes once,
and the app builds outfits for you, even from a single piece, based on the
weather, the occasion and your style.

Group 9, Mobile Application Training project.

## Features

- **Accounts:** sign up, log in, log out, reset password. The session stays after you close the app.
- **Digital closet:** add clothes with a photo, then browse, search, filter, edit, favorite and delete them.
- **Photo analysis on the phone:** when you add a photo, a small AI model suggests the clothing type and the main color.
- **Outfit generator:** choose an occasion and a style, and get an outfit built from your own closet. Regenerate, save and share it.
- **Style this item:** looks built around one piece.
- **Can I wear it?:** advice for an item based on today's weather.
- **Travel packing:** create a trip and get a packing list. Tick, add and remove items. Everything is saved.
- **Wardrobe analytics:** items per category, most worn items and colors, with a chart.
- **Saved looks and accessories.**
- **Profile and settings:** edit your name and photo. Dark mode and settings stay after a restart.
- **Works offline:** a banner shows when there is no connection, and your saved data still opens.

## Screenshots

Screenshots are in `docs/screenshots/light` and `docs/screenshots/dark`.

| Home | Closet | Generator |
|------|--------|-----------|
| ![Home](docs/screenshots/light/home.png) | ![Closet](docs/screenshots/light/closet.png) | ![Generator](docs/screenshots/light/generator.png) |

| Packing list | Analytics | Dark mode |
|--------------|-----------|-----------|
| ![Packing list](docs/screenshots/light/packing_list.png) | ![Analytics](docs/screenshots/light/analytics.png) | ![Home dark](docs/screenshots/dark/home.png) |

## Data source

The app keeps its data in a **SQLite database on the phone** (`sqflite`).
There is no server. The database has these tables: `users`, `clothing_items`,
`outfits`, `outfit_pieces`, `trips`, `packing_items`, `saved_looks` and
`app_meta`. It is filled once with starting clothes and outfits, so the app
does not open empty. Item photos are saved as files and the database stores
their path. Passwords are hashed with the `crypto` package, and the session and
the settings are stored with `shared_preferences`.

The only online call is the weather, from the **OpenWeatherMap** REST API.

## Architecture

```
screen (ui)  ->  provider (logic)  ->  repository (data)  ->  SQLite database
```

More in [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) and
[`docs/section_1_2.md`](docs/section_1_2.md).

## Packages used

| Package | Used for |
|---------|----------|
| `provider` | State management |
| `sqflite` | SQLite database on the phone |
| `shared_preferences` | Session and settings |
| `crypto` | Password hashing |
| `http` | Weather request |
| `connectivity_plus` | Detect when the phone is offline |
| `image_picker` | Take or pick a photo |
| `path_provider`, `path` | Save photos as files |
| `image` | Photo processing and color detection |
| `flutter_litert` | Run the clothing model on the phone |
| `fl_chart` | Charts in Analytics |
| `share_plus` | Share an outfit |
| `flutter_svg` | SVG icons |
| `sqflite_common_ffi` (dev) | Database tests |

Font: Poppins.

## How to run

1. Install [Flutter](https://docs.flutter.dev/get-started/install) (a recent stable version, 3.33 or newer) and an Android emulator, or connect a phone with USB debugging on.
2. Clone the repository:
   ```bash
   git clone https://github.com/Yousefy5/Staily.git
   cd Staily
   ```
3. Get the packages:
   ```bash
   flutter pub get
   ```
4. Add your weather key. Copy `env.example.json` to `env.json` and put your free
   [OpenWeatherMap](https://openweathermap.org/api) key inside:
   ```json
   { "WEATHER_API_KEY": "your-key-here" }
   ```
   `env.json` is ignored by git, so the key is never uploaded.
5. Run the app:
   ```bash
   flutter run --dart-define-from-file=env.json
   ```
   Without a key the app still runs. Only the weather features show a friendly message.

### Run the tests

```bash
flutter analyze
flutter test
```

### Build the release APK

```bash
flutter build apk --release --dart-define-from-file=env.json
```

The APK is in `build/app/outputs/flutter-apk/app-release.apk` and in the
repository **Releases**.

## Project structure

```
lib/
├── main.dart     App start, providers, theme and routes
├── data/         Models, SQLite database, seed data, repositories
├── logic/        Providers (state) and services (auth, weather, photo analysis, errors)
└── ui/           Screens, shared widgets, theme and routes
```

## Team

| Name | Part |
|------|------|
| Yousef | Team lead, structure, review |
| Sandy | Data layer and authentication |
| Yosr | Database, Closet, Add item, Style this item |
| Shahd | Entry and auth flow, presentation, APK |
| Lamar | Weather, Travel packing, Analytics |
| Losanda | Home, Saved, Settings |
| Manar | Profile, About, Accessories |
| Yassa | Generator, Outfit result, demo video |
| Heba | Packing list, README, screenshots, tests |
| Oraby | Final report |
