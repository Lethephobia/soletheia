import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/l10n.dart';
import 'package:soletheia/view/mint_detail/mint_detail.dart';

void main() {
  final mint = MintAccount(
    address: MintAccountAddress(AccountAddress(Uint8List(32)..last = 1)),
    program: TokenProgram.token2022,
    decimals: TokenDecimals(0),
    supply: TokenAmount(BigInt.one),
  );

  Future<void> showMint(WidgetTester tester, MintAccount account) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: CustomScrollView(slivers: [MintDetail(account, symbol: null)]),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Metadata'), 250);
  }

  testWidgets('shows mint extensions with their on-chain settings', (
    tester,
  ) async {
    await showMint(
      tester,
      mint.copyWith(
        extensions: [
          MintExtension.known(
            MintExtensionType.metadataPointer,
            value: MintExtensionValue.address(mint.address.value),
          ),
          const MintExtension.known(
            MintExtensionType.tokenMetadata,
            value: MintExtensionValue.metadata(
              TokenName('Reed'),
              TokenSymbol('REED'),
              null,
            ),
          ),
          const MintExtension.unknown(300),
        ],
      ),
    );
    expect(find.text('Extensions'), findsOneWidget);
    expect(find.text('MetadataPointer'), findsOneWidget);
    expect(find.text('Points to this mint'), findsOneWidget);
    expect(find.text('TokenMetadata'), findsOneWidget);
    expect(find.text('Reed · REED'), findsOneWidget);
    expect(find.text('Unknown extension #300'), findsOneWidget);
  });

  testWidgets('shows the empty state only for Token-2022', (tester) async {
    await showMint(tester, mint);
    expect(find.text('No extensions'), findsOneWidget);
    await showMint(tester, mint.copyWith(program: TokenProgram.original));
    expect(find.text('Extensions'), findsNothing);
    expect(find.text('No extensions'), findsNothing);
  });
}
