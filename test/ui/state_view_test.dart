import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:staily_app/ui/widgets/state_view.dart';

void main() {
  Widget app(ViewStatus status, {VoidCallback? onRetry}) => MaterialApp(
        home: Scaffold(
          body: StateView(
            status: status,
            onRetry: onRetry,
            child: const Text('content'),
          ),
        ),
      );

  testWidgets('loading shows a spinner', (tester) async {
    await tester.pumpWidget(app(ViewStatus.loading));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('content'), findsNothing);
  });

  testWidgets('empty shows its title', (tester) async {
    await tester.pumpWidget(app(ViewStatus.empty));
    expect(find.text('Nothing here yet'), findsOneWidget);
  });

  testWidgets('error offers a retry', (tester) async {
    var retried = false;
    await tester
        .pumpWidget(app(ViewStatus.error, onRetry: () => retried = true));
    await tester.tap(find.text('Try again'));
    expect(retried, isTrue);
  });

  testWidgets('content shows the screen', (tester) async {
    await tester.pumpWidget(app(ViewStatus.content));
    expect(find.text('content'), findsOneWidget);
  });
}
