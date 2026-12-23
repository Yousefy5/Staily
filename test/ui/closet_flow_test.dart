import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:staily_app/data/database/app_database.dart';
import 'package:staily_app/data/repositories/app_repository.dart';
import 'package:staily_app/data/repositories/sqlite_app_repository.dart';
import 'package:staily_app/logic/providers/closet_provider.dart';
import 'package:staily_app/logic/providers/theme_provider.dart';
import 'package:staily_app/ui/routes/app_routes.dart';
import 'package:staily_app/ui/screens/closet/closet_screen.dart';

void main() {
  late Database db;
  late AppRepository repository;

  setUpAll(sqfliteFfiInit);
  setUp(() async {
    // The no-isolate factory also works inside testWidgets' fake clock.
    db = await AppDatabase.open(
      factory: databaseFactoryFfiNoIsolate,
      path: inMemoryDatabasePath,
    );
    repository = await SqliteAppRepository.load(db);
  });
  tearDown(() => db.close());

  Future<void> pumpCloset(WidgetTester tester) async {
    // A phone-sized screen. On the wider default one, the item name on the
    // details screen is below the fold and is not built.
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ClosetProvider(repository: repository),
        child: const MaterialApp(
          onGenerateRoute: AppRoutes.onGenerateRoute,
          home: ClosetScreen(),
        ),
      ),
    );
  }

  Future<void> search(WidgetTester tester, String text) async {
    await tester.enterText(find.byKey(const ValueKey('closet-search')), text);
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester, String field, String value) async {
    final dropdown = find.byKey(ValueKey('field-$field'));
    await tester.ensureVisible(dropdown);
    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text(value).last);
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Save item'));
    await tester.tap(find.text('Save item'));
    await tester.pumpAndSettle();
  }

  testWidgets('shows seeded items and an empty search state', (tester) async {
    await pumpCloset(tester);
    expect(find.text('White Oversized Tee'), findsOneWidget);
    await search(tester, 'zzz');
    expect(find.text('No items match your search'), findsOneWidget);
  });

  testWidgets('the add form validates, then saves the item', (tester) async {
    await pumpCloset(tester);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await save(tester);
    expect(find.text('Required'), findsNWidgets(4));

    await tester.enterText(
        find.byKey(const ValueKey('field-Name')), 'Test Tee');
    await tester.enterText(find.byKey(const ValueKey('field-Color')), 'Green');
    await choose(tester, 'Type', 'top');
    await choose(tester, 'Season', 'summer');
    await save(tester);

    await search(tester, 'test tee');
    expect(find.text('top · green'), findsOneWidget);
    expect(await db.query('clothing_items', where: "name = 'Test Tee'"),
        hasLength(1));
  });

  testWidgets('edits an item from its details', (tester) async {
    await pumpCloset(tester);
    await tester.tap(find.text('White Oversized Tee'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit item'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byKey(const ValueKey('field-Name')), 'Renamed Tee');
    await save(tester);

    expect(find.text('Renamed Tee'), findsOneWidget);
    final rows = await db.query('clothing_items', where: "id = 'i1'");
    expect(rows.single['name'], 'Renamed Tee');
  });

  testWidgets('deletes only after confirmation', (tester) async {
    await pumpCloset(tester);
    final delete = find.byTooltip('Delete White Oversized Tee');
    await tester.tap(delete);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(delete, findsOneWidget);

    await tester.tap(delete);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('White Oversized Tee'), findsNothing);
    expect(await db.query('clothing_items', where: "id = 'i1'"), isEmpty);
  });

  test('dark mode is remembered', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    ThemeProvider(prefs).setThemeMode(ThemeMode.dark);
    expect(ThemeProvider(prefs).themeMode, ThemeMode.dark);
  });
}
