import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/button_group.dart';

void main() {
  testWidgets('the import arrow follows menu state across window sizes', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(599, 800);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final calls = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: TonalSplitButton(
              icon: Icons.add,
              label: 'Create',
              onPressed: () => calls.add('Create'),
              menuTooltip: 'Import',
              menuActions: [
                (
                  label: 'Import mnemonic',
                  icon: Icons.key,
                  onPressed: () => calls.add('Import'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final arrow = find.byTooltip('Import');
    final rotation = find.descendant(
      of: arrow,
      matching: find.byType(AnimatedRotation),
    );
    final button = find.descendant(
      of: arrow,
      matching: find.byType(FilledButton),
    );
    void checkArrow(bool open) {
      expect(tester.widget<AnimatedRotation>(rotation).turns, open ? 0.5 : 0.0);
      final shape =
          tester.widget<FilledButton>(button).style!.shape!.resolve({})!
              as RoundedRectangleBorder;
      expect(
        shape.borderRadius.resolve(TextDirection.ltr).topLeft.x,
        open ? 20 : 4,
      );
      expect(
        tester.getCenter(find.byIcon(Icons.expand_more)).dx,
        tester.getCenter(arrow).dx - (open ? 0 : 1),
      );
    }

    for (final width in [599.0, 600.0, 599.0]) {
      tester.view.physicalSize = Size(width, 800);
      await tester.pumpAndSettle();
      checkArrow(false);
      await tester.tap(arrow);
      await tester.pumpAndSettle();
      checkArrow(true);
      expect(
        find.byType(width < 600 ? BottomSheet : MenuItemButton),
        findsOneWidget,
      );
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      checkArrow(false);
      expect(calls, isEmpty);
    }
  });
}
