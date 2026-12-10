import 'dart:ui' as ui;

import 'package:application/application.dart';
import 'package:bs58/bs58.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/app.dart';
import 'package:soletheia/responsive.dart';
import 'package:soletheia/routing.dart';
import 'package:soletheia/wallet_account.dart';

import '../../support/pump_wallet_widget.dart';
import '../../support/wallet_account_test_container.dart';

class _CountingRepository extends TestWalletAccountRepository {
  int subscriptions = 0;

  @override
  Stream<List<WalletAccount>> watchAll() {
    subscriptions++;
    return super.watchAll();
  }
}

void main() {
  testWidgets(
    'checks private key routes using the existing account subscription',
    (tester) async {
      final repository = _CountingRepository();
      await repository.save(
        const TestUnitOfWork(),
        WalletAccount(
          address: AccountAddress(Uint8List(32)),
          mnemonicDerivation: MnemonicDerivation(
            mnemonicId: MnemonicId(Uint8List(16)),
            derivationPath: DerivationPath.parse('m/44/501/0/0'),
          ),
        ),
      );
      final container = await walletAccountTestContainer(
        repository: repository,
      );
      await pumpWalletWidget(
        tester,
        UncontrolledProviderScope(container: container, child: const App()),
      );
      final router = container.read(routerProvider);
      final subscriptions = repository.subscriptions;
      const path = '/trade/accounts/private-keys';
      router.go(path);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/trade/accounts');

      await repository.save(
        const TestUnitOfWork(),
        WalletAccount(address: AccountAddress(Uint8List(32)..last = 1)),
      );
      await tester.pumpAndSettle();
      router.go(path);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, path);
      expect(repository.subscriptions, subscriptions);
    },
  );

  testWidgets(
    'rounds the mnemonic list as a group and private keys separately',
    (tester) async {
      final repository = TestWalletAccountRepository();
      for (var index = 0; index < 3; index++) {
        await repository.save(
          const TestUnitOfWork(),
          WalletAccount(
            address: AccountAddress(Uint8List(32)..[31] = index),
            mnemonicDerivation: MnemonicDerivation(
              mnemonicId: MnemonicId(Uint8List(16)..[0] = index),
              derivationPath: DerivationPath.parse('m/44/501/0/0'),
            ),
          ),
        );
      }
      await repository.save(
        const TestUnitOfWork(),
        WalletAccount(address: AccountAddress(Uint8List(32)..[0] = 1)),
      );
      final container = await walletAccountTestContainer(
        repository: repository,
      );
      await pumpWalletWidget(
        tester,
        UncontrolledProviderScope(container: container, child: const App()),
      );
      container.read(routerProvider).go('/trade/accounts');
      await tester.pumpAndSettle();
      const corner = Radius.circular(16);
      final mnemonics = find.widgetWithText(ListTile, 'Mnemonic · 1 account');
      final tiles = [
        mnemonics.at(0),
        mnemonics.at(1),
        mnemonics.at(2),
        find.widgetWithText(ListTile, 'Private key imports'),
      ];
      expect(
        tiles.map((tile) {
          final surface = find
              .ancestor(of: tile, matching: find.byType(Material))
              .first;
          return tester.widget<Material>(surface).borderRadius;
        }),
        [
          const BorderRadius.vertical(top: corner),
          BorderRadius.zero,
          const BorderRadius.vertical(bottom: corner),
          const BorderRadius.all(corner),
        ],
      );
    },
  );

  testWidgets('long pressing an account opens its actions without switching', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final repository = TestWalletAccountRepository();
    final current = WalletAccount(address: AccountAddress(Uint8List(32)));
    final other = WalletAccount(
      address: AccountAddress(Uint8List(32)..[31] = 1),
    );
    await repository.save(const TestUnitOfWork(), current);
    await repository.save(const TestUnitOfWork(), other);
    final container = await walletAccountTestContainer(repository: repository);
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(container: container, child: const App()),
    );
    final router = container.read(routerProvider);
    router.go('/trade/accounts/private-keys');
    for (final width in [390.0, 700.0]) {
      tester.view.physicalSize = Size(width, 844);
      await tester.pumpAndSettle();
      final address = find.text(base58.encode(other.address.bytes));
      await tester.longPress(address);
      await tester.pumpAndSettle();
      final menuItem = width == 390 ? ListTile : MenuItemButton;
      for (final action in [
        'Copy account address',
        'Export private key',
        'Delete',
      ]) {
        expect(find.widgetWithText(menuItem, action), findsOneWidget);
      }
      if (width == 390) {
        expect(find.byType(BottomSheet), findsOneWidget);
      }
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
      expect(find.text('Export private key'), findsNothing);
      expect(router.state.uri.path, '/trade/accounts/private-keys');
      expect(
        await container.read(currentWalletAccountAddressProvider.future),
        current.address,
      );
    }
  });

  testWidgets('groups derived accounts and selects the group for a member', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1024, 768);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final repository = TestWalletAccountRepository();
    final id = MnemonicId(Uint8List(16));
    WalletAccount derived(int index) {
      return WalletAccount(
        address: AccountAddress(Uint8List(32)..[31] = index),
        mnemonicDerivation: MnemonicDerivation(
          mnemonicId: id,
          derivationPath: DerivationPath.parse('m/44/501/$index/0'),
        ),
      );
    }

    final member = derived(10);
    final first = derived(2);
    for (final walletAccount in [
      member,
      WalletAccount(address: AccountAddress(Uint8List(32))),
      first,
      derived(3),
    ]) {
      await repository.save(const TestUnitOfWork(), walletAccount);
    }
    final container = await walletAccountTestContainer(repository: repository);
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(container: container, child: const App()),
    );
    final router = container.read(routerProvider);
    router.go('/trade');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Account menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Switch account'));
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
    expect(
      find.widgetWithText(ListTile, 'Private key imports'),
      findsOneWidget,
    );
    final mnemonicPath = '/trade/accounts/mnemonics/${base58.encode(id.bytes)}';
    expect(router.state.uri.path, mnemonicPath);
    expect(find.widgetWithText(AppBar, 'Mnemonic accounts'), findsOneWidget);
    expect(find.byType(DetailPanePlaceholder), findsNothing);
    final memberTile = find.widgetWithText(
      ListTile,
      member.mnemonicDerivation!.derivationPath.value,
    );
    expect(tester.widget<ListTile>(memberTile).selected, isTrue);
    await tester.tap(memberTile);
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/trade');
    expect(
      await container.read(currentWalletAccountAddressProvider.future),
      member.address,
    );
    router.go('/trade/accounts');
    await tester.pumpAndSettle();
    expect(find.byType(DetailPanePlaceholder), findsOneWidget);
    final imported = find.widgetWithText(ListTile, 'Private key imports');
    for (final tile in [group, imported]) {
      expect(tester.widget<ListTile>(tile).trailing, isNull);
      final surface = find
          .ancestor(of: tile, matching: find.byType(Material))
          .first;
      expect(
        tester.widget<Material>(surface).borderRadius,
        BorderRadius.circular(16),
      );
    }
    expect(
      tester.getTopLeft(imported).dy,
      greaterThan(tester.getBottomLeft(group).dy),
    );
    await tester.tap(find.text('Private key imports'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/trade/accounts/private-keys');
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = call.arguments['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final clickedRow = find.widgetWithText(
      ListTile,
      base58.encode(Uint8List(32)),
    );
    final tile = tester.renderObject<RenderBox>(clickedRow);
    final click = tile.localToGlobal(const Offset(24, 20));
    Future<int> backgroundPixel() async {
      final boundary = find
          .ancestor(of: clickedRow, matching: find.byType(RepaintBoundary))
          .first;
      final box = tester.renderObject<RenderRepaintBoundary>(boundary);
      final point = box.globalToLocal(tile.localToGlobal(const Offset(10, 15)));
      final pixel = await tester.runAsync(() async {
        final image = await box.toImage();
        final bytes = await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        );
        final value = bytes!.getUint32(
          (image.width * point.dy.floor() + point.dx.floor()) * 4,
        );
        image.dispose();
        return value;
      });
      return pixel!;
    }

    final initialColor = await backgroundPixel();
    final outside = tester.getCenter(group);
    final pointer = await tester.createGesture(
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryMouseButton,
    );
    await pointer.addPointer(location: outside);
    await pointer.moveTo(click);
    await pointer.down(click);
    await pointer.up();
    await tester.pumpAndSettle();
    expect(find.text('Export private key'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
    final menuSurface = find
        .ancestor(
          of: find.widgetWithText(MenuItemButton, 'Export private key'),
          matching: find.byType(Material),
        )
        .first;
    expect(tester.getTopLeft(menuSurface).dx, closeTo(click.dx, 1));
    await pointer.moveTo(tester.getCenter(find.text('Copy account address')));
    await tester.pumpAndSettle();
    await pointer.moveTo(outside);
    await pointer.down(outside);
    await pointer.up();
    await tester.pumpAndSettle();
    expect(find.text('Copy account address'), findsNothing);
    expect(router.state.uri.path, '/trade/accounts/private-keys');
    expect(await backgroundPixel(), initialColor);
    await pointer.moveTo(click);
    await pointer.down(click);
    await pointer.up();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Copy account address'));
    await tester.pumpAndSettle();
    expect(copied, base58.encode(Uint8List(32)));
    expect(
      await container.read(currentWalletAccountAddressProvider.future),
      member.address,
    );
    expect(router.state.uri.path, '/trade/accounts/private-keys');
    await tester.tap(find.text(base58.encode(Uint8List(32))));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/tokens');
    expect(
      await container.read(currentWalletAccountAddressProvider.future),
      AccountAddress(Uint8List(32)),
    );
    Future<void> openSwitcher() async {
      await tester.tap(find.byTooltip('Account menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Switch account'));
      await tester.pumpAndSettle();
    }

    await openSwitcher();
    final privateTile = find.widgetWithText(
      ListTile,
      base58.encode(Uint8List(32)),
    );
    expect(tester.widget<ListTile>(privateTile).selected, isTrue);
    await tester.tap(group);
    await tester.pumpAndSettle();
    expect(privateTile, findsNothing);
    expect(tester.widget<ListTile>(group).selected, isTrue);
    expect(tester.widget<ListTile>(memberTile).selected, isFalse);
    expect(
      await container.read(currentWalletAccountAddressProvider.future),
      AccountAddress(Uint8List(32)),
    );
    await tester.tap(group, buttons: kSecondaryMouseButton);
    await tester.pumpAndSettle();
    expect(find.text('Export private key'), findsNothing);
    await tester.tap(memberTile, buttons: kSecondaryMouseButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Copy account address'));
    await tester.pumpAndSettle();
    expect(copied, base58.encode(member.address.bytes));
    expect(
      router.state.uri.path,
      '/tokens/accounts/mnemonics/${base58.encode(id.bytes)}',
    );
    expect(
      await container.read(currentWalletAccountAddressProvider.future),
      AccountAddress(Uint8List(32)),
    );
    router.go('/trade');
    await tester.pumpAndSettle();
    await openSwitcher();
    expect(tester.widget<ListTile>(privateTile).selected, isTrue);
  });
}
