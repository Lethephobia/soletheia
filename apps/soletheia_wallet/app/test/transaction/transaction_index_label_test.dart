import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/token/token_detail_tile.dart';
import 'package:soletheia/transaction/transaction_index_label.dart';

void main() {
  testWidgets('keeps indices next to titles across lengths and text scales', (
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
                  TokenDetailTile(
                    title: Text('Row $index'),
                    titleSuffix: TransactionIndexLabel(index),
                    subtitle: const Text('Program'),
                    onTap: null,
                  ),
              ],
            ),
          ),
        ),
      );
      final titleStart = tester.getTopLeft(find.text('Row 0')).dx;
      for (final index in indices) {
        expect(tester.getTopLeft(find.text('Row $index')).dx, titleStart);
        final number = tester.getRect(find.text('#$index'));
        expect(
          number.left - tester.getRect(find.text('Row $index')).right,
          8,
        );
      }
      expect(tester.takeException(), isNull);
    }
  });
}
