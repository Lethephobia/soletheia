import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/app.dart';
import 'package:soletheia/network.dart';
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
        find.text(cluster.defaultEndpoint.value.toString()),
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
    await tap(find.text('RPC endpoints'));
    await tap(find.text('Mainnet'));
    await tester.enterText(
      find.byType(TextFormField),
      Cluster.devnet.defaultEndpoint.value.toString(),
    );
    await tap(find.text('Save'));
    expect(
      find.text('This RPC endpoint belongs to a different cluster.'),
      findsOneWidget,
    );
    await tester.enterText(
      find.byType(TextFormField),
      'https://custom.example',
    );
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 800);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('https://custom.example'), findsOneWidget);
    await tap(find.text('Save'));
    expect(find.text('https://custom.example'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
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
      find.widgetWithText(RadioListTile<Cluster>, 'https://custom.example'),
      findsOneWidget,
    );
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
