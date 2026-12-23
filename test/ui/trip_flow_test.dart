import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:staily_app/data/database/app_database.dart';
import 'package:staily_app/data/repositories/sqlite_app_repository.dart';
import 'package:staily_app/logic/providers/packing_provider.dart';
import 'package:staily_app/ui/routes/app_routes.dart';
import 'package:staily_app/ui/screens/travel_packing/travel_packing_screen.dart';

void main() {
  late Database db;
  late SqliteAppRepository repository;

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

  Future<void> pumpTrips(WidgetTester tester) async {
    // Tall enough to show the form and the saved trips together.
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => PackingProvider(repository: repository),
        child: const MaterialApp(
          onGenerateRoute: AppRoutes.onGenerateRoute,
          home: TravelPackingScreen(),
        ),
      ),
    );
  }

  Future<void> createTrip(WidgetTester tester) async {
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Destination'), 'Luxor');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Number of days'), '4');
    await tester.tap(find.widgetWithText(FilterChip, 'walk'));
    await tester.tap(find.text('Generate packing list'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
  }

  testWidgets('creating a trip saves it with its items', (tester) async {
    await pumpTrips(tester);
    await createTrip(tester);

    expect(find.text('4 days, 5 items'), findsOneWidget);
    expect(await db.query('trips'), hasLength(1));
    expect(await db.query('packing_items'), hasLength(5));
  });

  testWidgets('deleting a trip asks first, then removes it', (tester) async {
    await pumpTrips(tester);
    await createTrip(tester);
    final delete = find.byTooltip('Delete Luxor');

    await tester.tap(delete);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(delete, findsOneWidget);

    await tester.tap(delete);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(delete, findsNothing);
    expect(await db.query('trips'), isEmpty);
    expect(await db.query('packing_items'), isEmpty);
  });
}
