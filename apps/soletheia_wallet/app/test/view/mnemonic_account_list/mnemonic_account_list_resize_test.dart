import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:bs58/bs58.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/app.dart';
import 'package:soletheia/routing.dart';
import 'package:soletheia/view/mnemonic_account_list.dart';

import '../../support/account_test_container.dart';
import '../../support/pump_wallet_widget.dart';

void main() {
  testWidgets(
    'resizing a scrolled mnemonic list keeps scrolling and the shared app bar working',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(839, 640);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      final repository = TestAccountRepository();
      final id = MnemonicId(Uint8List(16));
      for (var index = 0; index < 32; index++) {
        await repository.save(
          const TestUnitOfWork(),
          Account(
            address: AccountAddress(Uint8List(32)..[31] = index),
            mnemonicDerivation: MnemonicDerivation(
              mnemonicId: id,
              derivationPath: DerivationPath.parse('m/44/501/$index/0'),
            ),
          ),
        );
      }
      final container = await accountTestContainer(repository: repository);
      await pumpWalletWidget(
        tester,
        UncontrolledProviderScope(container: container, child: const App()),
      );
      final router = container.read(routerProvider);
      final location =
          '/tokens/settings/accounts/mnemonics/${base58.encode(id.bytes)}';
      router.go(location);
      await tester.pumpAndSettle();

      final list = find.descendant(
        of: find.byType(MnemonicAccountListView),
        matching: find.byType(ListView),
      );
      double offset() {
        final scrollable = find.descendant(
          of: list,
          matching: find.byType(Scrollable),
        );
        return tester.state<ScrollableState>(scrollable).position.pixels;
      }

      Future<void> resize(double width) async {
        tester.view.physicalSize = Size(width, 640);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(router.state.uri.path, location);
      }

      for (var cycle = 0; cycle < 2; cycle++) {
        await tester.drag(list, const Offset(0, -300));
        await tester.pumpAndSettle();
        final compactOffset = offset();
        expect(compactOffset, greaterThan(0));
        await resize(838);
        expect(offset(), compactOffset);
        await resize(840);
        final shell = tester.state<NestedScrollViewState>(
          find.byType(NestedScrollView),
        );
        await tester.drag(list, const Offset(0, -300));
        await tester.pumpAndSettle();
        expect(
          shell.outerController.offset,
          shell.outerController.position.maxScrollExtent,
        );
        expect(shell.outerController.offset, greaterThan(0));
        final wideOffset = offset();
        expect(wideOffset, greaterThan(0));
        await resize(841);
        expect(offset(), wideOffset);
        await tester.drag(list, const Offset(0, 120));
        await tester.pumpAndSettle();
        expect(shell.outerController.offset, 0);
        await resize(839);
      }
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );
}
