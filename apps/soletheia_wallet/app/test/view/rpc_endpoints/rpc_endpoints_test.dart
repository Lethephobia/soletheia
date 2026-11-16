import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/app.dart';

import '../../support/account_test_container.dart';
import '../../support/pump_wallet_widget.dart';

class _Verifier implements RpcEndpointVerifier {
  @override
  Future<void> verify(Cluster cluster, Uri endpoint) async {
    if (cluster != Cluster.mainnet || endpoint.host != 'custom.example') {
      throw const RpcClusterMismatch();
    }
  }
}

void main() {
  testWidgets('switches to Devnet and edits Mainnet without switching back', (
    tester,
  ) async {
    final accounts = TestAccountRepository();
    await accounts.save(
      const TestUnitOfWork(),
      Account(address: AccountAddress(Uint8List(32))),
    );
    final container = await accountTestContainer(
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

    expect(find.text('Mainnet'), findsNothing);
    await tap(find.byTooltip('Account menu'));
    expect(find.byType(BottomSheet), findsOneWidget);
    await tap(find.text('Switch cluster'));
    await tap(find.text('Devnet'));
    expect(find.text('Devnet'), findsNothing);
    await tap(find.byTooltip('Account menu'));
    await tap(find.text('Settings'));
    await tap(find.text('RPC endpoints'));
    await tap(find.text('Mainnet'));
    await tester.enterText(
      find.byType(TextFormField),
      Cluster.devnet.defaultEndpoint.toString(),
    );
    await tap(find.text('Save'));
    expect(
      find.text('This endpoint belongs to a different cluster.'),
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
    await tap(find.text('Switch cluster'));
    expect(
      find.descendant(
        of: find.widgetWithText(MenuItemButton, 'Devnet'),
        matching: find.byIcon(Icons.check),
      ),
      findsOneWidget,
    );
  });
}
