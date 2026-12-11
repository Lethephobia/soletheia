import 'package:application/account.dart';
import 'package:application/program.dart';
import 'package:application/transaction.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/l10n.dart';
import 'package:soletheia/view/transaction_instruction_detail/transaction_instruction_argument_field.dart';
import 'package:soletheia/view/transaction_instruction_detail/transaction_instruction_arguments.dart';

void main() {
  const address = 'So11111111111111111111111111111111111111112';
  final arguments = [
    const DecodedInstructionArgument(
      name: 'enabled',
      docs: ['  ', ''],
      type: ProgramIdlType.primitive('bool'),
      value: DecodedInstructionValue.boolean(true),
    ),
    DecodedInstructionArgument(
      name: 'recipient',
      type: const ProgramIdlType.primitive('pubkey'),
      value: DecodedInstructionValue.publicKey(
        AccountAddress.fromBase58(address),
      ),
    ),
    const DecodedInstructionArgument(
      name: 'memo',
      type: ProgramIdlType.primitive('string'),
      value: DecodedInstructionValue.string('a\r\nb'),
    ),
    const DecodedInstructionArgument(
      name: 'params',
      type: ProgramIdlType.defined(name: 'Params'),
      value: DecodedInstructionValue.structure({
        'flags': DecodedInstructionValue.array([
          DecodedInstructionValue.boolean(false),
        ]),
      }),
    ),
    DecodedInstructionArgument(
      name: 'data',
      type: const ProgramIdlType.primitive('bytes'),
      value: DecodedInstructionValue.array([
        DecodedInstructionValue.integer(BigInt.from(255)),
      ]),
    ),
    const DecodedInstructionArgument(
      name: 'label',
      type: ProgramIdlType.primitive('string'),
      value: DecodedInstructionValue.string(address),
    ),
    const DecodedInstructionArgument(
      name: 'authority',
      type: ProgramIdlType.option(item: ProgramIdlType.primitive('pubkey')),
      value: DecodedInstructionValue.none(),
    ),
  ];

  testWidgets('groups numeric arguments without changing text or JSON', (
    tester,
  ) async {
    final values = [
      DecodedInstructionArgument(
        name: 'amount',
        type: const ProgramIdlType.primitive('u64'),
        value: DecodedInstructionValue.integer(
          BigInt.parse('18446744073709551615'),
        ),
      ),
      const DecodedInstructionArgument(
        name: 'offset',
        type: ProgramIdlType.primitive('f64'),
        value: DecodedInstructionValue.floatingPoint(-12345.678901),
      ),
      const DecodedInstructionArgument(
        name: 'memo',
        type: ProgramIdlType.primitive('string'),
        value: DecodedInstructionValue.string('1234567'),
      ),
      DecodedInstructionArgument(
        name: 'params',
        type: const ProgramIdlType.defined(name: 'Params'),
        value: DecodedInstructionValue.structure({
          'limit': DecodedInstructionValue.integer(BigInt.from(1234567)),
        }),
      ),
    ];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: TransactionInstructionArguments(arguments: values),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('18,446,744,073,709,551,615'), findsOneWidget);
    expect(find.text('-12,345.678901'), findsOneWidget);
    expect(find.text('1234567'), findsOneWidget);
    expect(find.text('{"limit":1234567}'), findsOneWidget);
    expect(find.byType(SelectionArea), findsOneWidget);
    for (final name in ['amount · u64', 'offset · f64', 'memo · string']) {
      final field = find.widgetWithText(
        TransactionInstructionArgumentField,
        name,
      );
      expect(field, findsOneWidget);
      expect(
        find.descendant(of: field, matching: find.byType(Material)),
        findsNothing,
      );
    }
  });

  testWidgets(
    'encloses only public keys and structured values on selectable surfaces',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 1200);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: TransactionInstructionArguments(arguments: arguments),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byType(TransactionInstructionArgumentField),
        findsNWidgets(7),
      );
      expect(find.text('Arguments'), findsNothing);
      expect(find.text(''), findsNothing);
      for (final (heading, text, enclosed) in [
        ('enabled · bool', 'true', false),
        ('recipient · pubkey', address, true),
        ('memo · string', r'"a\r\nb"', false),
        ('params · Params', '{"flags":[false]}', true),
        ('data · bytes', '[255]', true),
        ('label · string', address, false),
        ('authority · Option<pubkey>', 'null', false),
      ]) {
        final field = find.widgetWithText(
          TransactionInstructionArgumentField,
          heading,
        );
        final value = find.descendant(of: field, matching: find.text(text));
        final theme = Theme.of(tester.element(field));
        final surface = find.descendant(
          of: field,
          matching: find.byType(Material),
        );
        expect(
          find.descendant(of: field, matching: find.byType(SelectionArea)),
          enclosed ? findsOneWidget : findsNothing,
        );
        expect(
          tester.getBottomLeft(find.text(heading)).dy,
          lessThan(tester.getTopLeft(value).dy),
        );
        if (!enclosed) {
          expect(surface, findsNothing);
          expect(tester.getTopLeft(value).dx, 0);
          expect(
            tester.widget<Text>(value).style?.fontSize,
            theme.textTheme.bodyLarge?.fontSize,
          );
          continue;
        }
        expect(
          tester.widget<Material>(surface).color,
          theme.colorScheme.surfaceContainerLowest,
        );
        expect(tester.getSize(surface).width, 320);
        expect(
          tester.getBottomLeft(find.text(heading)).dy,
          lessThan(tester.getTopLeft(surface).dy),
        );
        expect(tester.getTopLeft(value).dx, 16);
        expect(tester.getTopRight(value).dx, 320 - 16);
      }
      final key = find.descendant(
        of: find.widgetWithText(
          TransactionInstructionArgumentField,
          'recipient · pubkey',
        ),
        matching: find.text(address),
      );
      final addressText = tester.widget<Text>(key);
      expect(addressText.maxLines, isNull);
      expect(
        tester.getSize(key).height,
        greaterThan(tester.getSize(find.text('true')).height),
      );
      expect(tester.takeException(), isNull);
      expect(find.byIcon(Icons.copy), findsNothing);
    },
  );
}
