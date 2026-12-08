import 'package:application/program.dart';
import 'package:application/transaction.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/l10n.dart';
import 'package:soletheia/view/transaction_instruction_detail/transaction_instruction_argument_tile.dart';
import 'package:soletheia/view/transaction_instruction_detail/transaction_instruction_arguments.dart';

void main() {
  const address = '11111111111111111111111111111111';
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
    'aligns scalar, address and structured values below their types',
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
      expect(find.byType(TransactionInstructionArgumentTile), findsNWidgets(3));
      for (final tile in tester.widgetList<ListTile>(find.byType(ListTile))) {
        expect(tile.trailing, isNull);
      }
      for (final (type, value) in [
        ('bool', find.text('true')),
        ('pubkey', find.text(address)),
        ('Params', find.textContaining('"flags"')),
      ]) {
        final label = find.text(type);
        expect(
          tester.getTopLeft(value).dy,
          greaterThanOrEqualTo(tester.getBottomLeft(label).dy),
        );
        expect(tester.getTopLeft(value).dx, tester.getTopLeft(label).dx);
      }
      expect(tester.takeException(), isNull);
      expect(find.byIcon(Icons.copy), findsNothing);
    },
  );
}
