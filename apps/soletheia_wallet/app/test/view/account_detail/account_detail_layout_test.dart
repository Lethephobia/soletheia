import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:bs58/bs58.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/app.dart';
import 'package:soletheia/routing.dart';
import 'package:soletheia/view/account_detail/account_detail_view.dart';

import '../../support/account_test_container.dart';
import '../../support/pump_wallet_widget.dart';

void main() {
  testWidgets('detail surface fits its rows and scrolls in a short pane', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1200, 800);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final repository = TestAccountRepository();
    final address = AccountAddress(Uint8List(32));
    final id = MnemonicId(Uint8List(16));
    await repository.save(
      const TestUnitOfWork(),
      Account(
        address: address,
        mnemonicDerivation: MnemonicDerivation(
          mnemonicId: id,
          derivationPath: DerivationPath.parse('m/44/501/0/0'),
        ),
      ),
    );
    final container = await accountTestContainer(repository: repository);
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(container: container, child: const App()),
    );
    final router = container.read(routerProvider);
    final listPath =
        '/tokens/settings/accounts/mnemonics/${base58.encode(id.bytes)}';
    router.go('$listPath/${base58.encode(address.bytes)}');
    await tester.pumpAndSettle();

    final detail = find.byType(AccountDetailView);
    final surface = find
        .descendant(
          of: detail,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Material &&
                widget.clipBehavior == Clip.antiAlias &&
                widget.borderRadius != null,
          ),
        )
        .first;
    final lastRow = find
        .descendant(of: detail, matching: find.byType(ListTile))
        .last;
    expect(tester.getRect(surface).bottom, tester.getRect(lastRow).bottom);
    expect(tester.getRect(surface).width, tester.getRect(detail).width);
    expect(
      tester.getRect(surface).bottom,
      lessThan(tester.getRect(detail).bottom),
    );

    tester.view.physicalSize = const Size(1200, 160);
    await tester.pumpAndSettle();
    final scrollable = find.descendant(
      of: detail,
      matching: find.byType(Scrollable),
    );
    final position = tester.state<ScrollableState>(scrollable).position;
    expect(position.maxScrollExtent, greaterThan(0));
    await tester.sendEventToBinding(
      PointerScrollEvent(
        position: tester.getCenter(scrollable),
        scrollDelta: const Offset(0, 150),
      ),
    );
    await tester.pumpAndSettle();
    expect(position.pixels, greaterThan(0));
    expect(tester.takeException(), isNull);
  });
}
