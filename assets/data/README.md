# St(AI)ly Clothing Catalog

This catalog contains one record for every clothing image file under `assets/images/clothes/`.

- Total image records: 234
- Boys: 76
- Girls: 158
- Runtime source: `lib/data/clothing_catalog.dart`
- Repository integration: `lib/data/mock_app_repository.dart`
- Human-readable catalog: `clothing_catalog.csv`
- Machine-readable catalog: `clothing_catalog.json`

Each record includes a stable ID, display name, category (`type`), color, season, gender, and the exact existing asset path. Existing IDs `i1` through `i16` were preserved so the predefined outfit references continue to resolve.

Categories used: `top`, `bottom`, `shoes`, `accessory`, `outer`, `dress`, `hijab`, `traditional`, and `outfit`.

Names describe visible garment type and color. Brand and material are intentionally left blank unless verified, rather than guessed.

There are 14 exact duplicate-image pairs in the source assets. All 234 files are retained as catalog entries to preserve the complete asset collection.
