import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/l10n.dart';
import 'package:soletheia/view/transaction_instruction_detail/transaction_instruction_field_label.dart';

void main() {
  const description = 'Number of items.\n\nMust be positive.';

  Future<void> showLabel(
    WidgetTester tester, {
    String name = 'count',
    List<String> docs = const ['Number of items.', '', 'Must be positive.'],
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: Center(
            child: TransactionInstructionFieldLabel(
              name: name,
              type: 'u8',
              docs: docs,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'shows a transient description on hover without moving the heading',
    (tester) async {
      await showLabel(tester);
      final icon = find.byIcon(Icons.info_outline);
      expect(
        tester.getSemantics(icon).label,
        'Description for count',
      );
      final heading = find.text('count · u8');
      final bounds = tester.getRect(heading);
      expect(tester.getCenter(icon).dx, greaterThan(bounds.right));
      expect(find.text(description), findsNothing);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer();
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(icon));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text(description), findsOneWidget);
      expect(tester.getRect(heading), bounds);
      await mouse.moveTo(Offset.zero);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text(description), findsNothing);
    },
  );

  testWidgets('shows help on long press without expanding on tap', (
    tester,
  ) async {
    await showLabel(tester);
    final icon = find.byIcon(Icons.info_outline);
    final label = find.byType(TransactionInstructionFieldLabel);
    final bounds = tester.getRect(label);
    await tester.tap(icon);
    await tester.pumpAndSettle();
    expect(find.text(description), findsNothing);
    expect(tester.getRect(label), bounds);
    await tester.longPress(icon);
    await tester.pumpAndSettle();
    expect(find.text(description), findsOneWidget);
    expect(tester.getRect(label), bounds);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text(description), findsNothing);
  });

  testWidgets('shows help on keyboard focus and dismisses it on Escape', (
    tester,
  ) async {
    await showLabel(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(find.text(description), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text(description), findsNothing);
  });

  testWidgets('omits the help icon for blank documentation', (tester) async {
    await showLabel(tester, docs: const ['  ', '']);
    expect(find.byIcon(Icons.info_outline), findsNothing);
    expect(find.byType(Tooltip), findsNothing);
  });
}
