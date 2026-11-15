import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:bs58/bs58.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/app.dart';
import 'package:soletheia/routing.dart';

import '../../support/account_test_container.dart';
import '../../support/pump_wallet_widget.dart';

void main() {
  testWidgets('groups derived accounts and selects the group for a member', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1024, 768);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final repository = TestAccountRepository();
    final id = MnemonicId(Uint8List(16));
    Account derived(int index) {
      return Account(
        address: AccountAddress(Uint8List(32)..[31] = index),
        mnemonicDerivation: MnemonicDerivation(
          mnemonicId: id,
          derivationPath: DerivationPath.parse('m/44/501/$index/0'),
        ),
      );
    }

    final member = derived(10);
    final first = derived(2);
    for (final account in [
      member,
      Account(address: AccountAddress(Uint8List(32))),
      first,
      derived(3),
    ]) {
      await repository.save(const TestUnitOfWork(), account);
    }
    final container = await accountTestContainer(repository: repository);
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(container: container, child: const App()),
    );
    final router = container.read(routerProvider);
    router.go(
      '/tokens/settings/accounts/${base58.encode(member.address.bytes)}',
    );
    await tester.pumpAndSettle();
    final group = find.widgetWithText(ListTile, 'Mnemonic · 3 accounts');
    expect(tester.widget<ListTile>(group).selected, isTrue);
    expect(
      find.descendant(
        of: group,
        matching: find.text(base58.encode(first.address.bytes)),
      ),
      findsOneWidget,
    );
    expect(find.text('Imported private key'), findsOneWidget);
    await tester.tap(group);
    await tester.pumpAndSettle();
    final mnemonicPath =
        '/tokens/settings/accounts/mnemonics/${base58.encode(id.bytes)}';
    expect(router.state.uri.path, mnemonicPath);
    expect(find.widgetWithText(AppBar, 'Mnemonic accounts'), findsOneWidget);
    final memberTile = find.widgetWithText(
      ListTile,
      member.mnemonicDerivation!.derivationPath.value,
    );
    await tester.tap(memberTile);
    await tester.pumpAndSettle();
    expect(
      router.state.uri.path,
      '$mnemonicPath/${base58.encode(member.address.bytes)}',
    );
    expect(tester.widget<ListTile>(group).selected, isTrue);
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(router.state.uri.path, mnemonicPath);
    expect(memberTile, findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/tokens/settings/accounts');
    await tester.tap(find.text('Imported private key'));
    await tester.pumpAndSettle();
    expect(
      router.state.uri.path,
      '/tokens/settings/accounts/${base58.encode(Uint8List(32))}',
    );
  });
}
