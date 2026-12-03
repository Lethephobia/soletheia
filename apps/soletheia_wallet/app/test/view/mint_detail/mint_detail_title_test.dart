import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/l10n.dart';
import 'package:soletheia/view/mint_detail/mint_detail_title.dart';

void main() {
  testWidgets('shows the mint address only once when the name is missing', (
    tester,
  ) async {
    final mint = MintAccount(
      lamports: Lamports(BigInt.zero),
      data: AccountData(Uint8List(0)),
      address: MintAccountAddress(AccountAddress(Uint8List(32))),
      program: TokenProgram.token2022,
      decimals: TokenDecimals(6),
      supply: TokenAmount(BigInt.zero),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: FlexibleSpaceBar.createSettings(
            minExtent: 64,
            maxExtent: 136,
            currentExtent: 136,
            child: MintDetailTitle(mint: mint, info: const TokenDisplayInfo()),
          ),
        ),
      ),
    );

    expect(find.text('1' * 32), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(MintDetailTitle),
        matching: find.byType(Text),
      ),
      findsOneWidget,
    );
  });
}
