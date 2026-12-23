# data/database

`app_database.dart` creates, upgrades and seeds the sqflite database.
`seed_data.dart` holds the starting clothing items and outfits.

- To change the schema, add a new entry to the migrations list. Never edit a
  released one.
- `user_id` is `''` (guest) until sign-in is connected, so it has no foreign key.
- Screens go through `AppRepository`; `SqliteAppRepository` is what the app runs.
