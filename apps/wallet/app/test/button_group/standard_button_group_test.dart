import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/button_group.dart';

void main() {
  Widget group(double width, ValueChanged<String> onPressed) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: width,
            child: StandardButtonGroup(
              actions: [
                for (final label in ['Receive', 'Send', 'Swap'])
                  (
                    label: label,
                    icon: Icons.wallet,
                    onPressed: () => onPressed(label),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('pressing the middle button borrows width from its neighbors', (
    tester,
  ) async {
    String? selected;
    await tester.pumpWidget(group(650, (label) => selected = label));
    Rect bounds(String label) {
      return tester.getRect(find.widgetWithText(FilledButton, label));
    }

    final receive = bounds('Receive');
    final send = bounds('Send');
    final swap = bounds('Swap');
    final press = await tester.startGesture(send.center);
    await tester.pumpAndSettle();
    expect(bounds('Send').width, greaterThan(send.width));
    expect(bounds('Receive').width, lessThan(receive.width));
    expect(bounds('Swap').width, lessThan(swap.width));
    expect(bounds('Receive').left, receive.left);
    expect(bounds('Swap').right, swap.right);
    await press.up();
    await tester.pumpAndSettle();
    expect(selected, 'Send');
    expect(bounds('Send'), send);
  });

  for (final width in [390.0, 800.0]) {
    testWidgets('overflow actions remain usable in a ${width}dp window', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 800);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      String? selected;
      await tester.pumpWidget(group(210, (label) => selected = label));
      expect(find.text('Swap'), findsNothing);
      await tester.tap(find.byIcon(Icons.more_horiz));
      await tester.pumpAndSettle();
      expect(
        width < 600 ? find.byType(BottomSheet) : find.byType(MenuItemButton),
        findsWidgets,
      );
      await tester.tap(find.text('Swap'));
      await tester.pumpAndSettle();
      expect(selected, 'Swap');
      expect(tester.takeException(), isNull);
    });
  }
}
