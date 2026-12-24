import 'dart:async';
import 'dart:typed_data';
import 'dart:ui';

import 'package:application/application.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show AppBar, LinearProgressIndicator, ListTile, PinnedHeaderSliver, TabBar;
import 'package:soletheia/app.dart';
import 'package:soletheia/network.dart';
import 'package:soletheia/responsive.dart';
import 'package:soletheia/token.dart';
import 'package:soletheia/view/token_holding_detail/token_account_tile.dart';
import 'package:soletheia/view/token_list/token_balance_tile.dart';

import '../../support/find_detail_text.dart';
import '../../support/pump_wallet_widget.dart';
import '../../support/test_fungible_token_holding_reader.dart';
import '../../support/wallet_account_test_container.dart';

class _Holdings extends TestFungibleTokenHoldingReader {
  _Holdings({this.metadata});

  final TokenMetadata? metadata;
  int subscriptions = 0;
  final changes = StreamController<int>.broadcast();

  @override
  Stream<List<FungibleTokenHolding>> holdingsFor(AccountAddress owner) async* {
    subscriptions++;
    final mint = MintAccountAddress(owner);
    List<FungibleTokenHolding> holdings(int amount) {
      return [
        FungibleTokenHolding(
          mintAccount: MintAccount(
            lamports: Lamports(BigInt.zero),
            data: AccountData(Uint8List(0)),
            address: mint,
            metadata: metadata,
            program: TokenProgram.original,
            decimals: TokenDecimals(0),
            supply: TokenAmount(BigInt.from(amount)),
          ),
          accounts: [
            TokenAccount(
              lamports: Lamports(BigInt.zero),
              data: AccountData(Uint8List(0)),
              program: TokenProgram.original,
              address: TokenAccountAddress(owner),
              owner: owner,
              mint: mint,
              amount: TokenAmount(BigInt.from(amount)),
              delegatedAmount: TokenAmount(BigInt.zero),
              isAssociated: true,
            ),
          ],
        ),
      ];
    }

    yield holdings(100);
    yield* changes.stream.map(holdings);
  }
}

class _OffchainReader implements TokenOffchainMetadataReader {
  final requests = <TokenMetadataUri>[];

  @override
  Future<TokenOffchainMetadata> read(TokenMetadataUri uri) async {
    requests.add(uri);
    return const TokenOffchainMetadata(
      json: TokenMetadataJson('{"name":"Off-chain name"}'),
      name: TokenName('Off-chain name'),
    );
  }
}

class _Registry implements TokenRegistry {
  final requests = <Cluster>[];
  final response = Completer<TokenRegistryEntry>();
  @override
  Future<Map<MintAccountAddress, TokenRegistryEntry>> lookupMany(
    Cluster cluster,
    Set<MintAccountAddress> mints,
  ) async {
    requests.add(cluster);
    if (cluster == Cluster.devnet) return {};
    return {mints.single: await response.future};
  }
}

void main() {
  test(
    'additional metadata can update without resolving the token logo again',
    () {
      final address = AccountAddress(Uint8List(32));
      final metadata = TokenMetadata(
        source: TokenMetadataSource.metadataPointer(
          address: address,
          owner: address,
        ),
        name: const TokenName('Example'),
        symbol: const TokenSymbol('EX'),
      );
      final mint = MintAccount(
        lamports: Lamports(BigInt.zero),
        data: AccountData(Uint8List(0)),
        address: MintAccountAddress(address),
        program: TokenProgram.token2022,
        decimals: TokenDecimals(0),
        supply: TokenAmount(BigInt.one),
        metadata: metadata,
      );
      final before = TokenDisplayInfoQuery(Cluster.devnet, {mint});
      final after = TokenDisplayInfoQuery(Cluster.devnet, {
        mint.copyWith(
          metadata: metadata.copyWith(
            additionalMetadata: TokenAdditionalMetadata({
              'image': 'https://example.org/image.png',
            }),
          ),
        ),
      });
      expect(after, before);
      expect(after.hashCode, before.hashCode);
    },
  );

  for (final width in [390.0, 1200.0]) {
    testWidgets('keeps display info subscribed across tabs at ${width}dp', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 820);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final registry = _Registry();
      final owner = AccountAddress(Uint8List(32));
      final uri = TokenMetadataUri.tryParse('https://example.test/token.json')!;
      final offchain = _OffchainReader();
      final holdings = _Holdings(
        metadata: TokenMetadata(
          source: TokenMetadataSource.metaplex(address: owner, owner: owner),
          name: const TokenName(''),
          symbol: const TokenSymbol(''),
          uri: uri,
        ),
      );
      addTearDown(holdings.changes.close);
      final repository = TestWalletAccountRepository();
      await repository.save(
        const TestUnitOfWork(),
        WalletAccount(address: owner),
      );
      final container = await walletAccountTestContainer(
        repository: repository,
        holdingReader: (_) => holdings,
        tokenRegistry: registry,
        offchainReader: offchain,
      );
      await pumpWalletWidget(
        tester,
        UncontrolledProviderScope(container: container, child: const App()),
      );
      expect(registry.requests, [Cluster.mainnet]);
      await tester.tap(find.text('Non-fungible'));
      await tester.pumpAndSettle();
      registry.response.complete(
        const TokenRegistryEntry(
          name: TokenName('Registry token'),
          symbol: TokenSymbol('REG'),
        ),
      );
      holdings.changes.add(125);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fungible'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(ListTile, '125 REG'), findsOneWidget);
      expect(registry.requests, [Cluster.mainnet]);
      expect(offchain.requests, [uri]);
      expect(holdings.subscriptions, 1);

      final tile = find.widgetWithText(ListTile, '125 REG');
      final before = tester.getRect(tile);
      holdings.changes.addError(const MintAccountReadFailed(FormatException()));
      await tester.pump();
      await tester.pump();
      final indicator = find.descendant(
        of: find.byType(PinnedHeaderSliver),
        matching: find.byType(LinearProgressIndicator),
      );
      final bar = tester.getRect(indicator);
      final tabs = tester.getRect(find.byType(TabBar));
      expect(bar.top, tabs.bottom);
      expect(bar.left, tabs.left);
      expect(bar.right, tabs.right);
      expect(bar.bottom, lessThan(before.top));
      expect(tester.getRect(tile), before);
      holdings.changes.add(125);
      await tester.pumpAndSettle();
      expect(indicator, findsNothing);
      expect(tester.getRect(tile), before);
    });
  }

  testWidgets('shares display info across panes, balance and supply updates', (
    tester,
  ) async {
    void expectBalance(String balance) {
      expect(find.widgetWithText(TokenBalanceTile, balance), findsOneWidget);
      expect(find.widgetWithText(TokenAccountTile, balance), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: findDetailText(balance),
        ),
        findsWidgets,
      );
    }

    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1100, 820);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final holdings = _Holdings();
    addTearDown(holdings.changes.close);
    final registry = _Registry();
    final repository = TestWalletAccountRepository();
    await repository.save(
      const TestUnitOfWork(),
      WalletAccount(address: AccountAddress(Uint8List(32))),
    );
    final container = await walletAccountTestContainer(
      repository: repository,
      holdingReader: (_) => holdings,
      tokenRegistry: registry,
    );
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(container: container, child: const App()),
    );
    expect(find.byType(DetailPanePlaceholder), findsOneWidget);
    await tester.tap(find.text('100'));
    await tester.pumpAndSettle();
    expect(find.byType(DetailPanePlaceholder), findsNothing);
    expect(registry.requests, [Cluster.mainnet]);
    holdings.changes.add(125);
    await tester.pumpAndSettle();
    expect(find.text('125'), findsWidgets);

    final logo = TokenImageUri(Uri.https('example.test', '/logo.png'));
    registry.response.complete(
      TokenRegistryEntry(
        name: const TokenName('Registry token'),
        symbol: const TokenSymbol('REG'),
        image: logo,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Registry token'), findsNWidgets(2));
    expectBalance('125 REG');
    expect(
      tester
          .widgetList<TokenAvatar>(find.byType(TokenAvatar))
          .map((avatar) => avatar.info.image),
      [logo, logo, logo],
    );

    holdings.changes.addError(const MintAccountReadFailed(FormatException()));
    await tester.pump();
    await tester.pump();
    expect(find.text('Registry token'), findsNWidgets(2));
    expectBalance('125 REG');
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    holdings.changes.add(150);
    await tester.pumpAndSettle();
    expectBalance('150 REG');
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(registry.requests, [Cluster.mainnet]);
    await container
        .read(currentClusterProvider.notifier)
        .select(Cluster.devnet);
    await tester.pumpAndSettle();
    expect(registry.requests, [Cluster.mainnet, Cluster.devnet]);
    expect(find.text('Registry token'), findsNothing);
  });
}
