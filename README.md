Staily
Staily is a Flutter mobile app that organizes your wardrobe. Add your clothesonce, and the app builds outfits for you, even from a single piece, based onthe weather, the occasion and your style.
Features
Digital closet: browse your clothes in a grid, filter them by type(all, top, bottom, shoes, accessories) and mark favorites with the heart
Item details: photo, type, color, season, brand, material and how manytimes you wore it, with a Style this item button
Outfit generator: choose the occasion, the style and the weather, thengenerate an outfit, regenerate it and save it
Today's outfit: the home screen shows an outfit for the weather, withquick actions: Add item, Pack a trip, Can I wear it? and Analytics
Travel packing: a packing list for your trip, grouped by category, withcheck boxes and a progress bar
Wardrobe analytics: how many items and favorites you have, and a count bytype, season and color, plus the most worn items
Reusable loading, empty and error states shared by all screens
Bottom navigation with five tabs: Home, Closet, Generate, Saved and Me
Screenshots
Landing	Home	Closet
<img src="docs/screenshots/landing.jpg" width="200" alt="Landing screen">	<img src="docs/screenshots/home.jpg" width="200" alt="Home screen">	<img src="docs/screenshots/closet.jpg" width="200" alt="Closet screen">

Item details	Generator	Analytics
<img src="docs/screenshots/item\_details.jpg" width="200" alt="Item details screen">	<img src="docs/screenshots/generator.jpg" width="200" alt="Generator screen">	<img src="docs/screenshots/analytics.jpg" width="200" alt="Analytics screen">
Tech
Flutter and Dart (Material 3)
State management: Provider
Navigation: named routes (`lib/routes/app\_routes.dart`)
Font: Inter
How to run
Install Flutter and anAndroid emulator (Android Studio) or connect a phone.
Clone the repo:
```bash   git clone https://github.com/Yousefy5/Staily.git   cd Staily   ```
Get the packages:
```bash   flutter pub get   ```
Run the app:
```bash   flutter run   ```
The app uses the Inter font, declared in `pubspec.yaml`. The font files mustbe in `assets/fonts/` (`Inter-Regular.ttf`, `Inter-Medium.ttf`,`Inter-SemiBold.ttf` and `Inter-Bold.ttf`). If a build fails on a missingasset, pull the latest branch.
Project structure
See `docs/section\_1\_2.md` for the `lib/` folder tree and what each folder does.
Team
Group 9, Mobile Application Training project.
Yousef, Yassa, Yosr, Lamar, Losanda, Abdallah, Shahd, Heba, Manar, Sandy