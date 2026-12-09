import 'package:application/program.dart';
import 'package:application/transaction.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/l10n.dart';
import 'package:soletheia/view/transaction_instruction_detail/transaction_instruction_argument_tile.dart';
import 'package:soletheia/view/transaction_instruction_detail/transaction_instruction_arguments.dart';

void main() {
  const address = 'So11111111111111111111111111111111111111112';
  const arguments = [
    DecodedInstructionArgument(
      name: 'enabled',
      type: ProgramIdlType.primitive('bool'),
      value: DecodedInstructionValue.boolean(true),
    ),
    DecodedInstructionArgument(
      name: 'recipient',
      type: ProgramIdlType.primitive('pubkey'),
      value: DecodedInstructionValue.string(address),
    ),
    DecodedInstructionArgument(
      name: 'memo',
      type: ProgramIdlType.primitive('string'),
      value: DecodedInstructionValue.string('a\r\nb'),
    ),
    DecodedInstructionArgument(
      name: 'params',
      type: ProgramIdlType.defined(name: 'Params'),
      value: DecodedInstructionValue.structure({
        'flags': DecodedInstructionValue.array([
          DecodedInstructionValue.boolean(false),
        ]),
      }),
    ),
  ];

  testWidgets(
    'aligns scalar, address and structured values at the trailing edge',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 1200);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: TransactionInstructionArguments(arguments: arguments),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(TransactionInstructionArgumentTile), findsNWidgets(4));
      for (final (type, value) in [
        ('bool', find.text('true')),
        ('pubkey', find.text(address)),
        ('string', find.text(r'"a\r\nb"')),
        ('Params', find.text('{"flags":[false]}')),
      ]) {
        final label = find.text(type);
        expect(
          tester.getTopLeft(value).dx,
          greaterThanOrEqualTo(tester.getTopRight(label).dx),
        );
        expect(tester.getTopRight(value).dx, 320 - 24);
      }
      final addressText = tester.widget<Text>(find.text(address));
      expect(addressText.maxLines, isNull);
      expect(
        tester.getSize(find.text(address)).height,
        greaterThan(tester.getSize(find.text('true')).height),
      );
      expect(tester.takeException(), isNull);
      expect(find.byIcon(Icons.copy), findsNothing);
    },
  );
}
