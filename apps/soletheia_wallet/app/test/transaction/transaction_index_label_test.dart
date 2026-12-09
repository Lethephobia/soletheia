import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/transaction/transaction_index_label.dart';

void main() {
  testWidgets('aligns trailing indices across index lengths and text scales', (
    tester,
  ) async {
    const indices = ['0', '10', '0.0', '12.34'];
    final display = tester.platformDispatcher;
    addTearDown(display.clearTextScaleFactorTestValue);

    for (final scale in [1.0, 2.0]) {
      display.textScaleFactorTestValue = scale;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                for (final index in indices)
                  ListTile(
                    title: Text('Row $index'),
                    trailing: TransactionIndexLabel(index),
                  ),
              ],
            ),
          ),
        ),
      );
      final titleStart = tester.getTopLeft(find.text('Row 0')).dx;
      final indexEnd = tester.getRect(find.text('#0')).right;
      for (final index in indices) {
        expect(tester.getTopLeft(find.text('Row $index')).dx, titleStart);
        final number = tester.getRect(find.text('#$index'));
        expect(number.right, indexEnd);
        expect(
          number.left,
          greaterThan(tester.getRect(find.text('Row $index')).right),
        );
      }
      expect(tester.takeException(), isNull);
    }
  });
}
