import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/token/token_detail_tile.dart';
import 'package:soletheia/transaction/transaction_index_label.dart';

void main() {
  testWidgets(
    'aligns account roles with the title and wraps them on narrow rows',
    (tester) async {
      final title = find.text('Token account');
      final suffix = find.text('#1 · Writable');
      for (final width in [640.0, 260.0]) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: width,
                child: const TokenDetailTile(
                  title: Text('Token account'),
                  titleSuffix: TransactionIndexLabel('1', suffix: 'Writable'),
                  wrapTitleSuffix: true,
                  subtitle: Text('Address'),
                  onTap: null,
                ),
              ),
            ),
          ),
        );
        final context = tester.element(suffix);
        expect(
          DefaultTextStyle.of(context).style.fontSize,
          Theme.of(context).textTheme.labelMedium?.fontSize,
        );
        if (width == 640) {
          double baseline(Finder text) {
            final box = tester.renderObject<RenderBox>(text);
            return tester.getTopLeft(text).dy +
                box.getDryBaseline(box.constraints, TextBaseline.alphabetic)!;
          }

          expect(baseline(suffix), closeTo(baseline(title), 0.01));
          expect(
            tester.getTopLeft(suffix).dx,
            tester.getTopRight(title).dx + 8,
          );
        } else {
          expect(tester.getTopLeft(suffix).dx, tester.getTopLeft(title).dx);
          expect(
            tester.getTopLeft(suffix).dy,
            greaterThanOrEqualTo(tester.getBottomLeft(title).dy),
          );
        }
        expect(tester.takeException(), isNull);
      }
    },
  );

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
