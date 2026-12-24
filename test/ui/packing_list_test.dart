import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:staily_app/data/database/app_database.dart';
import 'package:staily_app/data/models/trip.dart';
import 'package:staily_app/data/repositories/sqlite_app_repository.dart';
import 'package:staily_app/logic/providers/packing_provider.dart';
import 'package:staily_app/ui/screens/packing_list/packing_list_screen.dart';
import 'package:staily_app/ui/widgets/staily_button.dart';

void main() {
  late Database db;
  late SqliteAppRepository repository;

  const trip = Trip(
    id: 't1',
    destination: 'Luxor',
    days: 4,
    activities: ['walk'],
  );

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

  /// Saves [trip] with the generated list of 5 items, then opens the screen.
  Future<void> pumpList(
    WidgetTester tester, {
    Trip shown = trip,
    bool saveTrip = true,
  }) async {
    tester.view.physicalSize = const Size(400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    if (saveTrip) {
      await repository.addTrip(Trip(
        id: shown.id,
        destination: shown.destination,
        days: shown.days,
        activities: shown.activities,
        packingList: repository.generatePackingList(shown),
      ));
    }
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => PackingProvider(repository: repository),
        child: MaterialApp(home: PackingListScreen(trip: shown)),
      ),
    );
  }

  testWidgets('ticking an item saves it in the database', (tester) async {
    await pumpList(tester);
    expect(find.text('0 of 5 packed'), findsOneWidget);

    await tester.tap(find.byType(CheckboxListTile).first);
    await tester.pumpAndSettle();

    expect(find.text('1 of 5 packed'), findsOneWidget);
    expect(
      await db.query('packing_items', where: 'is_checked = 1'),
      hasLength(1),
    );
  });

  testWidgets('a ticked item is still ticked after a restart', (tester) async {
    await pumpList(tester);
    await tester.tap(find.byType(CheckboxListTile).first);
    await tester.pumpAndSettle();

    // A restart loads everything again from the same database.
    final reopened = await SqliteAppRepository.load(db);
    final items = reopened.getTrips().single.packingList;

    expect(items.where((i) => i.isChecked), hasLength(1));
  });

  testWidgets('adding an item saves it', (tester) async {
    await pumpList(tester);

    await tester.tap(find.widgetWithText(AppOutlineButton, 'Add item'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Item name'), 'Sunscreen');
    await tester.tap(find.widgetWithText(TextButton, 'Add'));
    await tester.pumpAndSettle();

    expect(find.text('Sunscreen'), findsOneWidget);
    expect(find.text('0 of 6 packed'), findsOneWidget);
    expect(await db.query('packing_items'), hasLength(6));
  });

  testWidgets('an empty item name is not accepted', (tester) async {
    await pumpList(tester);

    await tester.tap(find.widgetWithText(AppOutlineButton, 'Add item'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Add'));
    await tester.pumpAndSettle();

    expect(find.text('Enter an item name'), findsOneWidget);
    expect(await db.query('packing_items'), hasLength(5));
  });

  testWidgets('removing an item deletes it', (tester) async {
    await pumpList(tester);

    await tester.tap(find.byTooltip('Remove Toiletries'));
    await tester.pumpAndSettle();

    expect(find.text('Toiletries'), findsNothing);
    expect(find.text('0 of 4 packed'), findsOneWidget);
    expect(await db.query('packing_items'), hasLength(4));
  });

  testWidgets('a trip with no items shows the empty state', (tester) async {
    const empty = Trip(
      id: 't2',
      destination: 'Aswan',
      days: 2,
      activities: ['cafe'],
    );
    await repository.addTrip(empty);
    await pumpList(tester, shown: empty, saveTrip: false);

    expect(find.text('Nothing to pack yet'), findsOneWidget);
    expect(find.text('Add an item'), findsOneWidget);
  });

  testWidgets('a trip that was deleted shows the error state', (tester) async {
    await pumpList(tester, saveTrip: false);

    expect(
      find.text('This trip could not be found. It may have been deleted.'),
      findsOneWidget,
    );
  });
}
