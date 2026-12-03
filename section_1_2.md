1.2 Project structure (lib folder)
All the app code is inside the `lib/` folder. Each folder has one job, so everyteam member knows where to put a file and where to find one.
```lib/├── main.dart├── data/│   └── app\_repository.dart├── models/│   ├── clothing\_item.dart│   ├── outfit.dart│   ├── outfit\_piece.dart│   ├── packing\_item.dart│   ├── profile.dart│   └── trip.dart├── providers/│   ├── closet\_provider.dart│   ├── outfit\_provider.dart│   ├── packing\_provider.dart│   ├── profile\_provider.dart│   └── theme\_provider.dart├── routes/│   └── app\_routes.dart├── screens/│   ├── about/             about\_screen.dart│   ├── accessories/       accessories\_screen.dart│   ├── add\_item/          add\_item\_screen.dart│   ├── analytics/         analytics\_screen.dart│   ├── can\_i\_wear\_it/     can\_i\_wear\_it\_screen.dart│   ├── closet/            closet\_screen.dart│   ├── forgot\_password/   forgot\_password\_screen.dart│   ├── generator/         generator\_screen.dart│   ├── home/              home\_screen.dart│   ├── item\_details/      item\_details\_screen.dart│   ├── landing/           landing\_screen.dart│   ├── login/             login\_screen.dart│   ├── outfit\_result/     outfit\_result\_screen.dart│   ├── packing\_list/      packing\_list\_screen.dart│   ├── profile/           profile\_screen.dart│   ├── saved/             saved\_screen.dart│   ├── settings/          settings\_screen.dart│   ├── signup/            signup\_screen.dart│   ├── splash/            splash\_screen.dart│   ├── style\_item/        style\_item\_screen.dart│   └── travel\_packing/    travel\_packing\_screen.dart├── theme/│   ├── app\_colors.dart│   ├── app\_radius.dart│   ├── app\_spacing.dart│   ├── app\_text\_styles.dart│   ├── app\_theme.dart│   └── app\_typography.dart└── widgets/    ├── bottom\_nav.dart    ├── item\_card.dart    ├── nav\_header.dart    ├── staily\_button.dart    ├── staily\_chip.dart    ├── staily\_input.dart    ├── staily\_row.dart    ├── staily\_tile.dart    └── state\_view.dart```
What each folder does
Folder	What it contains
`main.dart`	The entry point. It creates the providers and the `MaterialApp` (light and dark theme, named routes).
`data/`	`AppRepository`: the one place that hands data (clothing items, outfits, trips, packing lists) to the rest of the app.
`models/`	Dart classes that describe the data: `ClothingItem`, `Outfit`, `OutfitPiece`, `PackingItem`, `Profile`, `Trip`.
`providers/`	State management with Provider. Each provider keeps one part of the app state and tells the screens when it changes (closet, outfits, packing, profile, theme).
`routes/`	`AppRoutes`: the name of every screen and the `onGenerateRoute` function that opens it.
`screens/`	The app screens, one sub-folder for each screen.
`theme/`	Colors for light and dark mode, text styles, spacing, radius, and `AppTheme` that puts them together.
`widgets/`	Reusable widgets used by many screens: buttons, input, chip, item card, tile, row, header, bottom navigation, and `StateView` for the loading, empty and error states.
Outside `lib/`
Folder or file	What it is
`assets/`	Inter font files, the logo and icon, and placeholder images (declared in `pubspec.yaml`).
`pubspec.yaml`	Packages, fonts and assets of the project.
`docs/`	The documentation sections.