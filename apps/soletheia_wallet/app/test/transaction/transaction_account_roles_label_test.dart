import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/transaction.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/l10n.dart';
import 'package:soletheia/token/token_detail_tile.dart';
import 'package:soletheia/transaction/transaction_account_roles_label.dart';

void main() {
  final address = AccountAddress(Uint8List(32));

  testWidgets('emphasizes signing and write access independently', (
    tester,
  ) async {
    for (final brightness in Brightness.values) {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: brightness),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: Column(
              children: [
                for (final (index, (signer, writable, source)) in [
                  (true, true, TransactionAccountSource.transaction),
                  (true, false, TransactionAccountSource.transaction),
                  (false, true, TransactionAccountSource.lookupTable),
                ].indexed)
                  TokenDetailTile(
                    title: const Text('Account'),
                    titleSuffix: TransactionAccountRolesLabel(
                      index: TransactionAccountIndex(index),
                      account: TransactionAccount(
                        pubkey: address,
                        signer: signer,
                        writable: writable,
                        source: source,
                      ),
                    ),
                    onTap: null,
                  ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final label in [
        '#0 · Fee payer · Signer · Writable',
        '#1 · Signer · Read-only',
        '#2 · Writable · Lookup table',
      ]) {
        final finder = find.text(label);
        final context = tester.element(finder);
        final colors = Theme.of(context).colorScheme;
        expect(colors.brightness, brightness);
        final base = DefaultTextStyle.of(context).style.color;
        final span = tester.widget<Text>(finder).textSpan! as TextSpan;
        expect(span.style?.color ?? base, colors.onSurfaceVariant);
        for (final part in span.children!.cast<TextSpan>()) {
          expect(
            part.style?.color ?? base,
            switch (part.text) {
              'Fee payer' || 'Signer' => colors.primary,
              'Writable' => colors.tertiary,
              _ => colors.onSurfaceVariant,
            },
            reason: part.text,
          );
        }
      }
    }
  });

  testWidgets(
    'aligns account roles with the title and wraps them on narrow rows',
    (tester) async {
      final title = find.text('System account');
      final suffix = find.text('#0 · Fee payer · Signer · Writable');
      for (final width in [720.0, 260.0]) {
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Scaffold(
              body: SizedBox(
                width: width,
                child: TokenDetailTile(
                  title: const Text('System account'),
                  titleSuffix: TransactionAccountRolesLabel(
                    index: TransactionAccountIndex(0),
                    account: TransactionAccount(
                      pubkey: address,
                      signer: true,
                      writable: true,
                      source: TransactionAccountSource.transaction,
                    ),
                  ),
                  wrapTitleSuffix: true,
                  subtitle: const Text('Address'),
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
        expect(
          tester.renderObject<RenderParagraph>(suffix).didExceedMaxLines,
          isFalse,
        );
        if (width == 720) {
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
}
