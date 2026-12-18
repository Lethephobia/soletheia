import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/app.dart';
import 'package:soletheia/network.dart';
import 'package:soletheia/responsive.dart';
import 'package:soletheia/routing.dart';
import 'package:soletheia/view/rpc_endpoints.dart';
import 'package:soletheia/view/settings/settings_list_tile.dart';
import 'package:soletheia/view/token_list/sol_balance_card.dart';
import 'package:soletheia/wallet_account/wallet_account_menu_header.dart';

import '../../support/pump_wallet_widget.dart';
import '../../support/wallet_account_test_container.dart';

class _Verifier implements RpcEndpointVerifier {
  @override
  Future<void> verify(Cluster cluster, RpcEndpoint endpoint) async {
    if (cluster != Cluster.mainnet || endpoint.value.host != 'custom.example') {
      throw const RpcClusterMismatch();
    }
  }
}

void main() {
  testWidgets('Settings keeps the RPC selection across resizing and Licenses', (
    tester,
  ) async {
    final accounts = TestWalletAccountRepository();
    await accounts.save(
      const TestUnitOfWork(),
      WalletAccount(address: AccountAddress(Uint8List(32))),
    );
    final container = await walletAccountTestContainer(repository: accounts);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(840, 800);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(container: container, child: const App()),
    );
    await tester.tap(find.byTooltip('Account menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Set the RPC URL for each cluster'), findsOneWidget);
    expect(find.text('View open source licenses'), findsOneWidget);
    expect(find.byType(DetailPanePlaceholder), findsOneWidget);
    final menu = find.widgetWithText(SettingsListTile, 'RPC endpoints');
    await tester.tap(menu);
    await tester.pumpAndSettle();
    expect(tester.widget<SettingsListTile>(menu).selected, isTrue);
    expect(find.byType(RpcEndpointsView), findsOneWidget);
    final router = container.read(routerProvider);
    final location = router.state.uri;
    await tester.tap(menu);
    await tester.pumpAndSettle();
    expect(router.state.uri, location);
    await tester.tap(find.text('Licenses'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(LicensePage), findsOneWidget);
    expect(menu, findsNothing);
    expect(find.byType(RpcEndpointsView), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(router.state.uri, location);
    expect(tester.widget<SettingsListTile>(menu).selected, isTrue);

    tester.view.physicalSize = const Size(839, 800);
    await tester.pumpAndSettle();
    expect(menu, findsNothing);
    expect(find.byType(RpcEndpointsView), findsOneWidget);
    tester.view.physicalSize = const Size(840, 800);
    await tester.pumpAndSettle();
    expect(tester.widget<SettingsListTile>(menu).selected, isTrue);
    expect(find.byType(RpcEndpointsView), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.widgetWithText(AppBar, 'Settings'),
        matching: find.byType(BackButton),
      ),
    );
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/tokens');
  });

  testWidgets('switches to Devnet and edits Mainnet without switching back', (
    tester,
  ) async {
    final accounts = TestWalletAccountRepository();
    await accounts.save(
      const TestUnitOfWork(),
      WalletAccount(address: AccountAddress(Uint8List(32))),
    );
    final container = await walletAccountTestContainer(
      repository: accounts,
      verifier: _Verifier(),
    );
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(container: container, child: const App()),
    );
    Future<void> tap(Finder target) async {
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    expect(find.byType(SolBalanceCard), findsOneWidget);
    expect(find.widgetWithText(SolBalanceCard, 'Mainnet'), findsNothing);
    await tap(find.byTooltip('Account menu'));
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(
      find.widgetWithText(WalletAccountMenuHeader, 'Mainnet'),
      findsOneWidget,
    );
    await tap(find.text('Switch cluster'));
    for (final cluster in Cluster.values) {
      expect(
        find.widgetWithText(
          RadioListTile<Cluster>,
          cluster.defaultEndpoint.value.host,
        ),
        findsOneWidget,
      );
    }
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(
      tester
          .widget<RadioGroup<Cluster>>(find.byType(RadioGroup<Cluster>))
          .groupValue,
      Cluster.mainnet,
    );
    await tap(find.text('Devnet'));
    expect(container.read(currentClusterProvider).value, Cluster.mainnet);
    await tap(find.text('Apply'));
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.widgetWithText(SolBalanceCard, 'Devnet'), findsNothing);
    await tap(find.byTooltip('Account menu'));
    expect(
      find.widgetWithText(WalletAccountMenuHeader, 'Devnet'),
      findsOneWidget,
    );
    await tap(find.text('Settings'));
    expect(find.byIcon(Icons.chevron_right), findsNothing);
    final firstTile = find.byType(SettingsListTile).first;
    expect(tester.getRect(firstTile).left, 24);
    await tap(find.text('RPC endpoints'));
    expect(find.byIcon(Icons.edit_outlined), findsNothing);
    for (final cluster in Cluster.values) {
      final host = find.text(cluster.defaultEndpoint.value.host);
      final tile = tester.widget<ListTile>(
        find.ancestor(of: host, matching: find.byType(ListTile)),
      );
      final description = switch (cluster) {
        Cluster.mainnet => 'Live network for real assets',
        Cluster.devnet => 'Development and application testing',
        Cluster.testnet => 'Validator and network testing',
      };
      expect(
        tile.subtitle,
        isA<Text>().having((text) => text.data, 'data', description),
      );
      expect(
        tester.getRect(find.text(description)).right,
        lessThan(tester.getRect(host).left),
      );
      expect(
        find.descendant(of: find.byWidget(tile.trailing!), matching: host),
        findsOneWidget,
      );
      expect(tester.widget<Text>(host).maxLines, 1);
      expect(tester.widget<Text>(host).overflow, TextOverflow.ellipsis);
    }
    expect(tester.getRect(firstTile).left, 24);
    await tap(find.text(Cluster.mainnet.defaultEndpoint.value.host));
    await tester.enterText(
      find.byType(TextFormField),
      Cluster.devnet.defaultEndpoint.value.toString(),
    );
    await tap(find.text('Save'));
    expect(
      find.text('This RPC endpoint belongs to a different cluster.'),
      findsOneWidget,
    );
    const customUrl = 'https://custom.example:8443/rpc?key=test';
    await tester.enterText(find.byType(TextFormField), customUrl);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 800);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    final dialogSurface = find
        .descendant(
          of: find.byType(Dialog),
          matching: find.byType(Material),
        )
        .first;
    expect(tester.getSize(dialogSurface).width, 560);
    expect(find.text(customUrl), findsOneWidget);
    await tap(find.text('Save'));
    expect(find.text(customUrl), findsNothing);
    await tap(find.text('custom.example'));
    expect(find.text(customUrl), findsOneWidget);
    await tap(find.text('Cancel'));
    final menu = find.widgetWithText(SettingsListTile, 'RPC endpoints');
    expect(tester.widget<SettingsListTile>(menu).selected, isTrue);
    expect(tester.getRect(menu).left, 16);
    expect(
      tester.getRect(menu).right,
      lessThan(tester.getRect(find.byType(RpcEndpointsView)).left),
    );
    await tap(
      find.descendant(
        of: find.byType(RpcEndpointsView),
        matching: find.byType(BackButton),
      ),
    );
    expect(find.byType(DetailPanePlaceholder), findsOneWidget);
    expect(tester.widget<SettingsListTile>(menu).selected, isFalse);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tap(find.byTooltip('Account menu'));
    expect(
      find.widgetWithText(WalletAccountMenuHeader, 'Devnet'),
      findsOneWidget,
    );
    final header = tester.getRect(find.byType(WalletAccountMenuHeader));
    expect(header.width, lessThanOrEqualTo(280));
    expect(header.right, lessThanOrEqualTo(tester.view.physicalSize.width));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer();
    await mouse.moveTo(tester.getCenter(find.text('Switch account')));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await mouse.removePointer();
    expect(
      find.widgetWithText(RadioListTile<Cluster>, 'custom.example'),
      findsOneWidget,
    );
    expect(find.text(customUrl), findsNothing);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(
      tester
          .widget<RadioGroup<Cluster>>(find.byType(RadioGroup<Cluster>))
          .groupValue,
      Cluster.devnet,
    );
    await tap(find.text('Testnet'));
    await tap(find.text('Cancel'));
    expect(container.read(currentClusterProvider).value, Cluster.devnet);
    expect(find.byType(AlertDialog), findsNothing);
  });
}
