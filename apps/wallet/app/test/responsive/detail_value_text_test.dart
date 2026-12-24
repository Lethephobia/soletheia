import 'package:application/token.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/l10n.dart';
import 'package:soletheia/responsive.dart';
import 'package:soletheia/token/token_amount_label.dart';

import '../support/find_detail_text.dart';

void main() {
  testWidgets(
    'copies each measurement independently without units or separators',
    (tester) async {
      final messenger = tester.binding.defaultBinaryMessenger;
      String? copied;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DetailValueText.numbers('12,345 / 200,000 CU'),
                DetailValueText.numbers('5,000 lamports'),
                DetailValueText.numbers('1,232 bytes'),
                DetailValueText.numbers('-0.25% (-25 bps)'),
                DetailValueText.parts(
                  'Epoch 1 · Max 12.5 USD1',
                  values: ['1', '12.5'],
                ),
                const TokenAmountLabel(
                  selectable: true,
                  amount: '1234.56',
                  symbol: TokenSymbol('USD2'),
                  symbolStyle: TextStyle(fontSize: 12),
                ),
                DetailValueText.parts(
                  '1970-01-01T00:00:00.000Z (Unix time 0)',
                  values: ['1970-01-01T00:00:00.000Z', '0'],
                ),
                const DetailValueText('memo 1,000 SOL'),
              ],
            ),
          ),
        ),
      );
      expect(find.byType(SelectionArea), findsNWidgets(12));
      final line = findDetailText('12,345 / 200,000 CU');
      expect(SelectionContainer.maybeOf(tester.element(line)), isNull);
      for (final text in [
        '12,345',
        '200,000',
        '5,000',
        '1,232',
        '-0.25',
        '-25',
        '1',
        '12.5',
        '1,234.56',
        '1970-01-01T00:00:00.000Z',
        '0',
        'memo 1,000 SOL',
      ]) {
        final field = find.text(text);
        expect(SelectionContainer.maybeOf(tester.element(field)), isNotNull);
        await tester.tap(field, kind: PointerDeviceKind.mouse);
        await tester.pump();
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await tester.pump();
        expect(copied, text);
      }
    },
  );
}
