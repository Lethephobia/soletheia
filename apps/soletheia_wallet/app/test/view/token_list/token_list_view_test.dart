import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/account.dart';
import 'package:soletheia/account/account_menu_header.dart';
import 'package:soletheia/app.dart';
import 'package:soletheia/l10n.dart';
import 'package:soletheia/network.dart';
import 'package:soletheia/responsive.dart';
import 'package:soletheia/routing.dart';
import 'package:soletheia/view.dart';
import 'package:soletheia/view/token_list/sol_balance_card.dart';
import 'package:soletheia/view/token_list/token_balance_tile.dart';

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

  testWidgets('displays the SOL balance and unit on a narrow card', (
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
              child: SolBalanceCard(
                cluster: Cluster.mainnet,
                lamports: lamports,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        baselineOf('SOL'),
        closeTo(baselineOf(lamports.toSol().toDecimalString()), 0.01),
      );
      expect(find.byIcon(Icons.copy), findsNothing);
    }
  });

  testWidgets(
    'previews SOL actions and offers an airdrop for an empty Devnet account',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      Future<void> showCard(double width, Cluster cluster, int amount) async {
        tester.view.physicalSize = Size(width, 800);
        await tester.pumpWidget(
          MaterialApp(
            key: UniqueKey(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Scaffold(
              body: SolBalanceCard(
                cluster: cluster,
                lamports: Lamports(BigInt.from(amount)),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      await showCard(390, Cluster.devnet, 0);
      await tester.tap(find.text('Request airdrop'));
      await tester.pumpAndSettle();
      expect(find.text('Preview: request a Devnet airdrop'), findsOneWidget);

      await showCard(390, Cluster.devnet, 45);
      expect(find.text('Request airdrop'), findsNothing);
      expect(find.byIcon(Icons.more_vert), findsNothing);

      await showCard(700, Cluster.mainnet, 0);
      expect(find.text('Request airdrop'), findsNothing);
      expect(find.byIcon(Icons.more_vert), findsNothing);
      await tester.tap(find.widgetWithText(FilledButton, 'Send'));
      await tester.pumpAndSettle();
      expect(find.text('Preview: send SOL'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Swap'));
      await tester.pumpAndSettle();
      expect(find.text('Preview: swap SOL'), findsOneWidget);
    },
  );

  testWidgets(
    'selects token quantities by long press or drag without opening the row',
    (tester) async {
      final holdings = await _Tokens()
          .watchByOwner(AccountAddress(Uint8List(32)))
          .first;
      var opened = false;
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Scaffold(
              body: TokenBalanceTile(
                token: holdings.last,
                info: const TokenDisplayInfo(),
                selected: false,
                onTap: () => opened = true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final amount = find.text('90071992547409.93');
      final paragraph = tester.renderObject<RenderParagraph>(
        find.descendant(of: amount, matching: find.byType(RichText)),
      );
      await tester.longPress(amount);
      await tester.pumpAndSettle();
      expect(paragraph.selections.single.isCollapsed, isFalse);
      expect(opened, isFalse);

      await tester.tapAt(const Offset(1, 300));
      await tester.pumpAndSettle();
      final bounds = tester.getRect(amount);
      final drag = await tester.startGesture(
        bounds.centerLeft + const Offset(1, 0),
        kind: PointerDeviceKind.mouse,
      );
      await drag.moveTo(bounds.center);
      await drag.moveTo(bounds.centerRight);
      await drag.up();
      await tester.pumpAndSettle();
      expect(
        paragraph.selections.single.textInside('90071992547409.93'),
        '90071992547409.93',
      );
      expect(opened, isFalse);
      await tester.tap(amount);
      await tester.pumpAndSettle();
      expect(opened, isTrue);
    },
  );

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
    final railWidth = tester.getSize(find.byType(NavigationRail)).width;
    tester.view.physicalSize = Size(railWidth + 839, 844);
    await tester.pumpAndSettle();
    expect(find.byType(TokenListView), findsOneWidget);
    expect(find.byType(TokenDetailView), findsNothing);
    tester.view.physicalSize = Size(railWidth + 840, 844);
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/tokens');
    expect(tester.getSize(find.byType(TokenListView)).width, 360);
    expect(
      tester.widget<ListTile>(find.widgetWithText(ListTile, '0')).selected,
      isFalse,
    );
    expect(find.byType(TokenDetailView), findsNothing);
    expect(find.byType(DetailPanePlaceholder), findsOneWidget);
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    expect(find.byType(DetailPanePlaceholder), findsNothing);
    expect(find.byType(TokenDetailView), findsNothing);
    await tester.tap(find.text('90071992547409.93'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, '1' * 32), findsOneWidget);
    expect(router.state.uri.path, '/tokens/mint/${'1' * 32}');
    expect(find.byType(TokenListView), findsNothing);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('ATA'), findsOneWidget);
    expect(find.text('Metadata unavailable'), findsOneWidget);
    tester.view.physicalSize = const Size(1000, 844);
    await tester.pumpAndSettle();
    final shellSurface = find
        .descendant(
          of: find.widgetWithText(AppBar, 'Tokens'),
          matching: find.byType(Material),
        )
        .first;
    final detailScroll = tester.state<ScrollableState>(
      find
          .ancestor(of: find.text('ATA'), matching: find.byType(Scrollable))
          .first,
    );
    final initialSurface = tester.widget<Material>(shellSurface);
    tester.view.physicalSize = const Size(1000, 400);
    await tester.pumpAndSettle();
    expect(detailScroll.position.maxScrollExtent, greaterThan(32));
    detailScroll.position.jumpTo(32);
    await tester.pumpAndSettle();
    final scrolledSurface = tester.widget<Material>(shellSurface);
    expect(scrolledSurface.color, initialSurface.color);
    expect(scrolledSurface.elevation, initialSurface.elevation);
    detailScroll.position.jumpTo(0);
    tester.view.physicalSize = const Size(1000, 844);
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(TokenListView)).width, 360);
    expect(find.text('SPL tokens'), findsOneWidget);
    expect(find.text('ATA'), findsOneWidget);
    expect(
      tester
          .widget<ListTile>(
            find.descendant(
              of: find.byType(TokenListView),
              matching: find.widgetWithText(ListTile, '90071992547409.93'),
            ),
          )
          .selected,
      isTrue,
    );
    await tester.tap(find.byTooltip('Expand navigation'));
    await tester.pumpAndSettle();
    expect(find.byType(TokenListView), findsNothing);
    expect(find.byType(TokenDetailView), findsOneWidget);
    expect(router.state.uri.path, '/tokens/mint/${'1' * 32}');
    await tester.tap(find.byTooltip('Collapse navigation'));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(TokenListView)).width, 360);
    tester.view.physicalSize = Size(railWidth + 1200, 844);
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(TokenListView)).width, 412);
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
