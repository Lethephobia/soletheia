import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/account.dart';
import 'package:soletheia/account/account_menu_header.dart';
import 'package:soletheia/app.dart';
import 'package:soletheia/l10n.dart';
import 'package:soletheia/network.dart';
import 'package:soletheia/routing.dart';
import 'package:soletheia/view.dart';
import 'package:soletheia/view/token_list/sol_balance_card.dart';

import '../../support/account_test_container.dart';
import '../../support/pump_wallet_widget.dart';

class _SolReader implements SolBalanceReader {
  _SolReader(this.endpoint, this.customEndpoint);

  final RpcEndpoint endpoint;
  final RpcEndpoint customEndpoint;

  @override
  Stream<Lamports> watch(AccountAddress owner) {
    final whole = endpoint == customEndpoint
        ? 3
        : endpoint == Cluster.devnet.defaultEndpoint
        ? 2
        : 1;
    return Stream.value(
      Lamports(BigInt.from(whole * 1000000000 + owner.bytes.first)),
    );
  }
}

class _Tokens implements TokenHoldingReader {
  @override
  Stream<List<TokenHolding>> watchByOwner(AccountAddress owner) {
    return Stream.value([
      TokenHolding(
        mintAccount: MintAccount(
          address: MintAccountAddress(AccountAddress(Uint8List(32)..[31] = 5)),
          program: TokenProgram.token2022,
          decimals: TokenDecimals(0),
        ),
        accounts: const [],
      ),
      TokenHolding(
        mintAccount: MintAccount(
          address: MintAccountAddress(owner),
          program: TokenProgram.original,
          decimals: TokenDecimals(2),
        ),
        accounts: [
          TokenAccount(
            owner: owner,
            isAssociated: true,
            address: TokenAccountAddress(owner),
            mint: MintAccountAddress(owner),
            amount: TokenAmount(BigInt.parse('9007199254740993')),
          ),
        ],
      ),
    ]);
  }
}

void main() {
  testWidgets(
    'distinguishes the open account menu from the SOL card beneath it',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(700, 800);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final repository = TestAccountRepository();
      await repository.save(
        const TestUnitOfWork(),
        Account(address: AccountAddress(Uint8List(32))),
      );
      final container = await accountTestContainer(repository: repository);
      await pumpWalletWidget(
        tester,
        UncontrolledProviderScope(container: container, child: const App()),
      );
      await tester.tap(find.byTooltip('Account menu'));
      await tester.pumpAndSettle();

      final menu = find.byType(AccountMenuHeader);
      final card = find.byType(SolBalanceCard);
      expect(tester.getRect(menu).overlaps(tester.getRect(card)), isTrue);
      Color? surfaceColor(Finder widget) {
        final surface = find
            .descendant(of: widget, matching: find.byType(Material))
            .first;
        return tester.widget<Material>(surface).color;
      }

      final colors = Theme.of(tester.element(menu)).colorScheme;
      expect(surfaceColor(menu), colors.surfaceContainerLow);
      expect(surfaceColor(card), colors.surfaceContainerHighest);
    },
  );

  testWidgets('aligns SOL with the amount even when the card is narrow', (
    tester,
  ) async {
    double baselineOf(String text) {
      final box = tester.renderObject<RenderBox>(find.text(text));
      final baseline = box.getDryBaseline(
        box.constraints,
        TextBaseline.alphabetic,
      )!;
      return box.localToGlobal(Offset(0, baseline)).dy;
    }

    for (final value in [BigInt.zero, BigInt.parse('1234567890123456789')]) {
      final lamports = Lamports(value);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Center(
            child: SizedBox(
              width: 240,
              child: SolBalanceCard(lamports: lamports),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        baselineOf('SOL'),
        closeTo(baselineOf(lamports.toSol().toDecimalString()), 0.01),
      );
    }
  });

  testWidgets('keeps the open mint when resizing between one and two panes', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final owner = AccountAddress(Uint8List(32));
    final repository = TestAccountRepository();
    await repository.save(const TestUnitOfWork(), Account(address: owner));
    final container = await accountTestContainer(
      repository: repository,
      holdingReader: (_) => _Tokens(),
      solReader: (endpoint) {
        return _SolReader(endpoint, Cluster.devnet.defaultEndpoint);
      },
    );
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(container: container, child: const App()),
    );
    final router = container.read(routerProvider);
    tester.view.physicalSize = const Size(840, 844);
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/tokens');
    expect(
      tester
          .widget<ListTile>(find.widgetWithText(ListTile, 'Token-2022'))
          .selected,
      isTrue,
    );
    expect(find.byType(TokenDetailView), findsOneWidget);
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    expect(find.byType(TokenDetailView), findsNothing);
    await tester.tap(find.text('Token Program (Original)'));
    await tester.pumpAndSettle();
    expect(find.text('Token details'), findsOneWidget);
    expect(router.state.uri.path, '/tokens/mint/${'1' * 32}');
    expect(find.byType(TokenListView), findsNothing);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('ATA'), findsOneWidget);
    expect(find.text('Metadata unavailable'), findsOneWidget);
    tester.view.physicalSize = const Size(1000, 844);
    await tester.pumpAndSettle();
    expect(find.text('SPL tokens'), findsOneWidget);
    expect(find.text('ATA'), findsOneWidget);
    expect(
      tester
          .widget<ListTile>(
            find.widgetWithText(ListTile, 'Token Program (Original)'),
          )
          .selected,
      isTrue,
    );
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('SPL tokens'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('renders exact amounts for the selected owner and endpoint', (
    tester,
  ) async {
    final first = AccountAddress(Uint8List(32));
    final second = AccountAddress(Uint8List(32)..[0] = 1);
    final custom = RpcEndpoint(Uri.parse('https://custom.example/rpc'));
    final repository = TestAccountRepository();
    for (final address in [first, second]) {
      await repository.save(const TestUnitOfWork(), Account(address: address));
    }
    final container = await accountTestContainer(
      repository: repository,
      holdingReader: (_) => _Tokens(),
      solReader: (endpoint) => _SolReader(endpoint, custom),
    );
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(container: container, child: const App()),
    );
    expect(find.text('1'), findsOneWidget);
    expect(find.text('90071992547409.93'), findsOneWidget);
    await container.read(currentAccountAddressProvider.notifier).select(second);
    await tester.pumpAndSettle();
    expect(find.text('1.000000001'), findsOneWidget);
    await container
        .read(currentClusterProvider.notifier)
        .select(Cluster.devnet);
    await tester.pumpAndSettle();
    expect(find.text('2.000000001'), findsOneWidget);
    await container
        .read(networkRepositoryProvider)
        .saveEndpoint(Cluster.devnet, custom);
    await tester.pumpAndSettle();
    expect(find.text('3.000000001'), findsOneWidget);
  });
}
