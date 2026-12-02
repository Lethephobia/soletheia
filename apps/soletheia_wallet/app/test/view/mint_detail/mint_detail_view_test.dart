import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/app.dart';
import 'package:soletheia/view.dart';
import 'package:soletheia/view/token_holding_detail/mint_detail_tile.dart';
import 'package:soletheia/view/token_list/token_balance_tile.dart';

import '../../support/pump_wallet_widget.dart';
import '../../support/wallet_account_test_container.dart';

class _Holdings implements FungibleTokenHoldingReader {
  const _Holdings(this.mint);

  final MintAccount mint;

  @override
  Stream<List<FungibleTokenHolding>> watchByOwner(AccountAddress owner) {
    return Stream.value([
      FungibleTokenHolding(mintAccount: mint, accounts: const []),
    ]);
  }
}

void main() {
  final mint = MintAccount(
    address: MintAccountAddress(AccountAddress(Uint8List(32)..last = 1)),
    program: TokenProgram.token2022,
    decimals: TokenDecimals(0),
    supply: TokenAmount(BigInt.one),
  );

  Future<void> showMint(WidgetTester tester, MintAccount account) async {
    final repository = TestWalletAccountRepository();
    await repository.save(
      const TestUnitOfWork(),
      WalletAccount(address: AccountAddress(Uint8List(32))),
    );
    final container = await walletAccountTestContainer(
      repository: repository,
      holdingReader: (_) => _Holdings(account),
    );
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(container: container, child: const App()),
    );
    await tester.tap(find.byType(TokenBalanceTile));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(MintDetailTile));
    await tester.pumpAndSettle();
  }

  Future<void> scrollTo(WidgetTester tester, Finder target) async {
    await tester.scrollUntilVisible(
      target,
      160,
      scrollable: find.descendant(
        of: find.byType(MintDetailView),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();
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
            value: MintExtensionValue.metadataPointer(
              metadataAddress: mint.address.value,
            ),
          ),
          MintExtension.known(
            MintExtensionType.tokenMetadata,
            value: MintExtensionValue.metadata(
              const TokenName('Reed'),
              const TokenSymbol('REED'),
              null,
              additionalMetadata: TokenAdditionalMetadata({
                'website': 'Raw on-chain value',
              }),
            ),
          ),
          const MintExtension.unknown(300),
        ],
      ),
    );
    await scrollTo(tester, find.text('website'));
    expect(find.text('Extensions'), findsOneWidget);
    expect(find.text('MetadataPointer'), findsOneWidget);
    expect(find.text('Points to this mint'), findsOneWidget);
    expect(find.text('TokenMetadata'), findsOneWidget);
    expect(find.text('Reed · REED'), findsOneWidget);
    expect(find.text('Unknown extension #300'), findsOneWidget);
    expect(find.text('website'), findsOneWidget);
    expect(find.text('Raw on-chain value'), findsOneWidget);
    expect(find.text('Website'), findsNothing);
  });

  for (final program in TokenProgram.values) {
    testWidgets(
      'shows the extensions empty state only for Token-2022 (${program.name})',
      (tester) async {
        await showMint(tester, mint.copyWith(program: program));
        await scrollTo(tester, find.text('Metadata'));
        final expected = program == TokenProgram.token2022
            ? findsOneWidget
            : findsNothing;
        expect(find.text('Extensions'), expected);
        expect(find.text('No extensions'), expected);
      },
    );
  }

  testWidgets('shows unavailable metadata as plain text below its heading', (
    tester,
  ) async {
    await showMint(tester, mint.copyWith(supply: TokenAmount(BigInt.zero)));
    expect(find.text('0'), findsOneWidget);
    expect(find.text('0 decimals'), findsOneWidget);
    final unavailable = find.text('Unavailable');
    await scrollTo(tester, unavailable);
    final heading = tester.getRect(find.text('Metadata'));
    final value = tester.getRect(unavailable);
    expect(value.left, heading.left);
    expect(value.top - heading.bottom, 4);
    expect(
      find.ancestor(of: unavailable, matching: find.byType(Card)),
      findsNothing,
    );
  });
}
