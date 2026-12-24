# Screen states audit (loading, empty, error)

Task: check that every screen has the shared loading, empty and error widgets, and report the ones missing.
Method: read the code of the 21 screens on `dev`. The app was not run for this report, so check the items marked *verify* on the phone.

## Result in one line

Only **2 of 21 screens** use the shared `StateView` (Analytics and Packing list). Most other screens do handle the empty case, but with their own plain text, so they look different from each other.

## Table

| Screen | Owner | Empty | Error | Loading | Shared `StateView`? | What to do |
|--------|-------|-------|-------|---------|---------------------|------------|
| Splash | Shahd | N/A | N/A | N/A | No | Nothing |
| Landing | Shahd | N/A | N/A | N/A | No | Nothing |
| Sign up | Shahd | N/A | Field errors, "email used" | Button loading | No | Nothing |
| Login | Shahd | N/A | Field errors, wrong password | Button loading | No | Nothing |
| Forgot password | Shahd | N/A | Field errors | Button loading | No | Nothing |
| Home | Losanda | Plain text | Snackbar | N/A | No | Use `StateView` for the empty outfit |
| Closet | Yosr | Plain text | `runSafely` on delete | N/A | No | **Use `StateView` for "No items here yet"** |
| Add item | Yosr | N/A | Validation and friendly errors | Saving and photo analysis | No | Nothing |
| Item details | Yosr | Plain text if the item is gone | N/A | N/A | No | Optional |
| Style this item | Yosr | Plain text | N/A | N/A | No | **Use `StateView` for "No matching items yet"** |
| Generator | Yassa | N/A | Snackbars, weather failure handled | Weather loading text | No | Nothing |
| Outfit result | Yassa | N/A | Snackbars | N/A | No | See "Other findings" |
| Can I wear it? | Lamar | N/A | `runSafely`, weather retry | Weather loading bar | No | Nothing |
| Travel packing | Lamar | Plain text "No trips yet" | `runSafely` on create and delete | Blocks double taps | No | **Use `StateView` for "No trips yet"** |
| Packing list | Heba | `StateView` | `StateView` + `runSafely` | N/A | **Yes** | Done |
| Analytics | Lamar | `StateView` | N/A | N/A | **Yes** | Nothing |
| Saved | Losanda | Own `_EmptyState` text | N/A | N/A | No | **Replace `_EmptyState` with `StateView`** |
| Accessories | Manar | Plain text | N/A | N/A | No | **Use `StateView` for the empty case** |
| Profile | Manar | N/A | N/A | N/A | No | Nothing |
| Edit profile | Manar | N/A | Message on save | Button loading | No | Nothing |
| Settings | Losanda | N/A | N/A | N/A | No | Nothing |
| About | Manar | N/A | N/A | N/A | No | Nothing |

## Why "loading" is rare

The database is loaded once before the app starts, and the screens read a copy kept in memory. So a list never waits on screen. A loading state is needed only where the app really waits: the weather call, saving a new item, and login. Those already have one.

## Screens to report (missing the shared widget)

Send this list to the owners (Yosr, Lamar, Losanda, Manar, Yassa, Shahd and Yousef have the review):

1. **Closet** (Yosr): empty and "no search match" are plain text.
2. **Style this item** (Yosr): empty is plain text.
3. **Travel packing** (Lamar): "No trips yet" is plain text.
4. **Saved** (Losanda): uses its own `_EmptyState` widget.
5. **Accessories** (Manar): empty is plain text.
6. **Home** (Losanda): the empty outfit message is plain text.

The fix is the same each time: wrap the body in `StateView(status: ..., emptyTitle: ..., child: ...)`. See `lib/ui/screens/packing_list/packing_list_screen.dart` for an example.

## Other findings

- `lib/ui/screens/outfit_result/outfit_result_screen.dart` is an **unused file** that only shows "Outfit Result - in progress". The real screen is `lib/ui/screens/generator/outfit_result_screen.dart`. Ask Yousef to delete the old file.
- Settings has a **Language row with no action** (a code comment says so). Remove it, or explain it as future work in the report.
- The Travel packing form uses plain `TextFormField` and `ElevatedButton` instead of the shared `AppInput` and `PrimaryButton`. It may look different from the other forms. *Verify* on the phone.
- `assets/images/clothes/girls/accessories/Poppins.zip` is a font zip inside the assets. It is not used and makes the APK bigger. Ask Yousef to remove it.
