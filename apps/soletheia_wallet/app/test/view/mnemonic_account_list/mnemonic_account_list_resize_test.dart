import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:bs58/bs58.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/app.dart';
import 'package:soletheia/routing.dart';
import 'package:soletheia/view/account_list/account_list_view.dart';
import 'package:soletheia/view/mnemonic_account_list.dart';

import '../../support/account_test_container.dart';
import '../../support/pump_wallet_widget.dart';

void main() {
  testWidgets('fills the detail pane even with a single account', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1000, 800);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final repository = TestAccountRepository();
    final id = MnemonicId(Uint8List(16));
    await repository.save(
      const TestUnitOfWork(),
      Account(
        address: AccountAddress(Uint8List(32)),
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
    container
        .read(routerProvider)
        .go('/tokens/accounts/mnemonics/${base58.encode(id.bytes)}');
    await tester.pumpAndSettle();
    final view = find.byType(MnemonicAccountListView);
    final surface = find
        .descendant(of: view, matching: find.byType(Material))
        .first;
    final tile = find.descendant(of: view, matching: find.byType(ListTile));
    expect(tester.getRect(surface), tester.getRect(view));
    final screenHeight =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    expect(tester.getRect(surface).bottom, screenHeight - 16);
    expect(
      tester.getRect(find.byType(AccountListView)).bottom,
      screenHeight - 16,
    );
    expect(
      tester.getRect(tile).bottom,
      lessThan(tester.getRect(surface).bottom - 16),
    );
    tester.view.physicalSize = const Size(390, 800);
    await tester.pumpAndSettle();
    expect(tester.getRect(surface), tester.getRect(view));
    expect(tester.getRect(surface).bottom, screenHeight);
  });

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
        await repository.save(
          const TestUnitOfWork(),
          Account(
            address: AccountAddress(
              Uint8List(32)
                ..[0] = 1
                ..[31] = index,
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
      final location = '/tokens/accounts/mnemonics/${base58.encode(id.bytes)}';
      router.go('/tokens/accounts');
      await tester.pumpAndSettle();
      final accountList = find.descendant(
        of: find.byType(AccountListView),
        matching: find.byType(CustomScrollView),
      );
      Finder headingSurface(String title) {
        return find
            .ancestor(of: find.text(title), matching: find.byType(Material))
            .first;
      }

      for (final width in [390.0, 1024.0]) {
        tester.view.physicalSize = Size(width, 640);
        await tester.pumpAndSettle();
        final position = tester
            .state<ScrollableState>(
              find.descendant(
                of: accountList,
                matching: find.byType(Scrollable),
              ),
            )
            .position;
        final first = headingSurface('Derived from mnemonic');
        final next = headingSurface('Imported from private key');
        final top = tester.getTopLeft(accountList).dy;
        position.jumpTo(0);
        await tester.pump();
        expect(tester.getTopLeft(first).dy, top + 16);
        position.jumpTo(40);
        await tester.pump();
        expect(tester.getTopLeft(first).dy, top);
        position.jumpTo(250);
        await tester.pump();
        expect(tester.getTopLeft(next).dy, top);
        expect(find.text('Derived from mnemonic').hitTestable(), findsNothing);
        position.jumpTo(0);
        await tester.pump();
      }
      router.go(location);
      await tester.pumpAndSettle();

      final list = find.descendant(
        of: find.byType(MnemonicAccountListView),
        matching: find.byType(ListView),
      );
      void expectListSurface({required double inset, required double radius}) {
        final view = find.byType(MnemonicAccountListView);
        final colors = Theme.of(tester.element(view)).colorScheme;
        final surface = tester.widget<Material>(
          find.descendant(of: view, matching: find.byType(Material)).first,
        );
        expect(surface.color, colors.surfaceContainer);
        expect(surface.borderRadius, BorderRadius.circular(radius));
        final appBar = find.descendant(of: view, matching: find.byType(AppBar));
        expect(tester.widget<AppBar>(appBar).backgroundColor, surface.color);
        final tile = find
            .descendant(of: list, matching: find.byType(ListTile))
            .first;
        final tileSurface = tester.widget<Material>(
          find.ancestor(of: tile, matching: find.byType(Material)).first,
        );
        expect(tileSurface.color, colors.surfaceContainerHigh);
        expect(tester.getRect(tile).left, tester.getRect(list).left + inset);
        expect(tester.getRect(tile).right, tester.getRect(list).right - inset);
      }

      double offset(Finder pane) {
        final scrollable = find.descendant(
          of: pane,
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

      await resize(390);
      expectListSurface(inset: 16, radius: 0);
      await resize(839);
      expectListSurface(inset: 24, radius: 0);
      for (var cycle = 0; cycle < 2; cycle++) {
        await tester.drag(list, const Offset(0, -300));
        await tester.pumpAndSettle();
        final compactOffset = offset(list);
        expect(compactOffset, greaterThan(0));
        await resize(838);
        expect(offset(list), compactOffset);
        await resize(840);
        expectListSurface(inset: 16, radius: 16);
        final left = find.descendant(
          of: find.byType(AccountListView),
          matching: find.byType(CustomScrollView),
        );
        final leftStart = offset(left);
        final sectionHeader = find.text('Imported from private key');
        if (cycle == 0) expect(sectionHeader.hitTestable(), findsOneWidget);
        expect(tester.getSize(left).width, 360);
        final header = find.text('Accounts').hitTestable();
        final headerTop = tester.getTopLeft(header).dy;
        await tester.drag(list, const Offset(0, -300));
        await tester.pumpAndSettle();
        expect(tester.getTopLeft(header).dy, headerTop);
        expect(offset(left), leftStart);
        final wideOffset = offset(list);
        expect(wideOffset, greaterThan(0));
        await resize(1024);
        expect(tester.getSize(left).width, 360);
        expect(tester.getSize(list).width, 592);
        await resize(1200);
        expect(tester.getSize(left).width, 412);
        expect(tester.getSize(list).width, 716);
        expect(offset(list), wideOffset);
        await tester.drag(list, const Offset(0, 120));
        await tester.pumpAndSettle();
        expect(tester.getTopLeft(header).dy, headerTop);
        final rightStart = offset(list);
        await tester.drag(left, const Offset(0, -220));
        await tester.pumpAndSettle();
        expect(offset(left), greaterThan(leftStart));
        expect(sectionHeader.hitTestable(), findsOneWidget);
        expect(offset(list), rightStart);
        expect(tester.getTopLeft(header).dy, headerTop);
        await tester.drag(left, const Offset(0, 120));
        await tester.pumpAndSettle();
        expect(tester.getTopLeft(header).dy, headerTop);
        expect(offset(list), rightStart);
        await resize(839);
      }
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );
}
