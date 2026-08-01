import 'package:app_update_gate/app_update_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const forcedResult = UpdateGateResult(
    status: UpdateStatus.forced,
    message: 'Update required to continue.',
    updateUrl: 'https://example.com/update',
  );

  const optionalResult = UpdateGateResult(
    status: UpdateStatus.optional,
    message: 'A new version is available.',
    updateUrl: 'https://example.com/update',
  );

  testWidgets('force dialog cannot be dismissed by tapping the barrier', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showForceUpdateDialog(context, forcedResult),
            child: const Text('open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Update required to continue.'), findsOneWidget);
    expect(find.text('Later'), findsNothing);

    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    expect(find.text('Update required to continue.'), findsOneWidget);
  });

  testWidgets('optional dialog dismisses on Later', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showOptionalUpdateDialog(context, optionalResult),
            child: const Text('open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('A new version is available.'), findsOneWidget);

    await tester.tap(find.text('Later'));
    await tester.pumpAndSettle();
    expect(find.text('A new version is available.'), findsNothing);
  });
}
