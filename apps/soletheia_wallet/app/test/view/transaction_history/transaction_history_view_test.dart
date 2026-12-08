import 'dart:async';
import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:clock/clock.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soletheia/app.dart';
import 'package:soletheia/network.dart';
import 'package:soletheia/responsive.dart';
import 'package:soletheia/routing.dart';
import 'package:soletheia/view/transaction_detail.dart';
import 'package:soletheia/view/transaction_history.dart';
import 'package:soletheia/wallet_account.dart';

import '../../support/pump_wallet_widget.dart';
import '../../support/wallet_account_test_container.dart';

class _HistoryReader implements TransactionHistoryReader {
  final addresses = <AccountAddress>[];
  final heads = <StreamController<TransactionHistoryWindow>>[];
  final cursors = <TransactionSignature>[];
  final pages = <Completer<TransactionHistoryWindow>>[];

  @override
  Stream<TransactionHistoryWindow> watchByAddress(
    AccountAddress address, {
    required TransactionHistoryWindowRequest window,
  }) {
    expect(window, const TransactionHistoryWindowRequest.latest());
    addresses.add(address);
    final head = StreamController<TransactionHistoryWindow>();
    heads.add(head);
    return head.stream;
  }

  @override
  Future<TransactionHistoryWindow> fetchByAddress(
    AccountAddress address, {
    required TransactionHistoryWindowRequest window,
  }) {
    expect(address, addresses.last);
    cursors.add((window as OlderTransactionHistory).cursor);
    final page = Completer<TransactionHistoryWindow>();
    pages.add(page);
    return page.future;
  }
}

void main() {
  final first = AccountAddress(Uint8List(32)..last = 1);
  final second = AccountAddress(Uint8List(32)..last = 2);
  late _HistoryReader mainnet;
  late _HistoryReader custom;
  late ProviderContainer container;

  TransactionHistoryEntry entry(int id) {
    return TransactionHistoryEntry(
      signature: TransactionSignature(Uint8List(64)..last = id),
      slot: Slot(id),
      blockTime: id == 1 ? BlockTime.fromUnixSeconds(1000) : null,
      err: id == 1
          ? const TransactionExecutionError.transaction('BlockhashNotFound')
          : null,
      confirmationStatus: TransactionConfirmationStatus.finalized,
      memo: TransactionMemo('memo $id'),
    );
  }

  TransactionHistoryWindow window(List<int> ids, {bool hasOlder = false}) {
    return TransactionHistoryWindow(
      entries: ids.map(entry).toList(),
      hasOlder: hasOlder,
      hasNewer: false,
    );
  }

  Future<void> openHistory(WidgetTester tester) async {
    final repo = TestWalletAccountRepository();
    for (final address in [first, second]) {
      await repo.save(const TestUnitOfWork(), WalletAccount(address: address));
    }
    mainnet = _HistoryReader();
    custom = _HistoryReader();
    container = await walletAccountTestContainer(
      repository: repo,
      historyReader: (endpoint) {
        return endpoint == Cluster.mainnet.defaultEndpoint ? mainnet : custom;
      },
    );
    await pumpWalletWidget(
      tester,
      UncontrolledProviderScope(container: container, child: const App()),
    );
    expect(mainnet.heads, isEmpty);
    await tester.tap(find.text('History'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump();
  }

  testWidgets(
    'shows a one-line memo preview and preserves the full memo in detail',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 740);
      addTearDown(tester.view.reset);
      await openHistory(tester);
      const memo =
          'Payment\r\nfor December\nincluding all outstanding invoices and delivery fees.';
      final transaction = entry(2).copyWith(memo: const TransactionMemo(memo));
      mainnet.heads.single.add(window([]).copyWith(entries: [transaction]));
      await tester.pumpAndSettle();

      final preview = find.text(
        'Payment for December including all outstanding invoices and delivery fees.',
      );
      final text = tester.widget<Text>(preview);
      expect(text.maxLines, 1);
      expect(text.overflow, TextOverflow.ellipsis);
      expect(
        tester.renderObject<RenderParagraph>(preview).didExceedMaxLines,
        isTrue,
      );
      await tester.tap(preview);
      await tester.pumpAndSettle();
      expect(find.text(memo), findsOneWidget);
      expect(tester.widget<Text>(find.text(memo)).maxLines, isNull);
    },
  );

  testWidgets('updates trailing time without reloading history', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 740);
    addTearDown(tester.view.reset);
    await openHistory(tester);
    final time = clock.now().subtract(const Duration(seconds: 58));
    final recent = entry(3).copyWith(blockTime: BlockTime(time));
    final signature = recent.signature.toBase58();
    mainnet.heads.single.add(
      window([]).copyWith(
        entries: [
          recent,
          entry(2).copyWith(confirmationStatus: null),
        ],
      ),
    );
    await tester.pumpAndSettle();
    final row = find.widgetWithText(ListTile, signature);
    final tile = tester.widget<ListTile>(row);
    final avatar = find.descendant(
      of: row,
      matching: find.byType(CircleAvatar),
    );
    final colors = Theme.of(tester.element(row)).colorScheme;
    expect(tester.getSize(avatar), const Size.square(36));
    expect(
      tester.widget<CircleAvatar>(avatar).backgroundColor,
      colors.surfaceContainerLowest,
    );
    final check = find.descendant(
      of: avatar,
      matching: find.byIcon(Icons.check),
    );
    expect(IconTheme.of(tester.element(check)).color, colors.onSurfaceVariant);
    expect(tile.trailing, isNotNull);
    expect(
      tester.widget<ListTile>(find.widgetWithText(ListTile, 'memo 2')).trailing,
      isNull,
    );
    expect(find.text('Succeeded'), findsOneWidget);
    expect(find.byTooltip(signature), findsNothing);
    final title = tester.widget<Text>(find.text(signature));
    expect(title.maxLines, 1);
    expect(title.overflow, TextOverflow.ellipsis);
    final trailing = find.byWidget(tile.trailing!);
    expect(
      find.descendant(of: trailing, matching: find.text('Just now')),
      findsOneWidget,
    );
    expect(
      tester.getRect(trailing).left,
      greaterThan(tester.getRect(find.text(signature)).right),
    );
    expect(find.text('Slot 3'), findsNothing);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('1 min ago'), findsOneWidget);
    await tester.pump(const Duration(minutes: 4));
    expect(find.text('5 min ago'), findsOneWidget);
    await tester.pump(const Duration(minutes: 55));
    expect(find.text('1 hour ago'), findsOneWidget);
    await tester.pump(const Duration(hours: 22));
    expect(find.text('23 hours ago'), findsOneWidget);
    await tester.pump(const Duration(hours: 1));
    expect(find.text('1 day ago'), findsOneWidget);
    await tester.pump(const Duration(days: 5));
    expect(find.text('6 days ago'), findsOneWidget);
    await tester.pump(const Duration(days: 1));
    expect(
      find.text(time.toLocal().toIso8601String().split('T').first),
      findsOneWidget,
    );
    expect(mainnet.heads, hasLength(1));
    expect(mainnet.pages, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('replaces a pending timestamp when the block time changes', (
    tester,
  ) async {
    await openHistory(tester);
    final now = clock.now();
    final head = mainnet.heads.single;
    head.add(
      window([]).copyWith(
        entries: [
          entry(
            2,
          ).copyWith(blockTime: BlockTime(now.add(const Duration(seconds: 5)))),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Just now'), findsOneWidget);
    head.add(
      window([]).copyWith(
        entries: [
          entry(2).copyWith(
            blockTime: BlockTime(now.subtract(const Duration(hours: 2))),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('2 hours ago'), findsOneWidget);
    head.add(window([2]));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(hours: 1));
    expect(
      tester.widget<ListTile>(find.widgetWithText(ListTile, 'memo 2')).trailing,
      isNull,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'keeps the selected signature across layout sizes and returns to the list',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1600, 840);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await openHistory(tester);
      mainnet.heads.single.add(window([3, 2], hasOlder: true));
      await tester.pumpAndSettle();
      expect(find.byType(DetailPanePlaceholder), findsOneWidget);
      expect(find.byType(TransactionHistoryView), findsOneWidget);
      await tester.tap(find.text('Load older'));
      mainnet.pages.single.complete(window([1]));
      await tester.pumpAndSettle();
      await tester.tap(find.text('memo 1'));
      await tester.pumpAndSettle();
      final router = container.read(routerProvider);
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        '/transactions/${entry(1).signature.toBase58()}',
      );
      final list = find.byType(TransactionHistoryView);
      final detail = find.byType(TransactionDetailView);
      expect(
        find.descendant(of: detail, matching: find.text('Slot')),
        findsOneWidget,
      );
      final local = entry(1).blockTime!.value.toLocal();
      final iso = tester
          .widget<Text>(
            find.descendant(
              of: detail,
              matching: find.textContaining(
                RegExp(r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}[+-]\d{2}:\d{2}$'),
              ),
            ),
          )
          .data!;
      expect(iso, startsWith(local.toIso8601String().split('.').first));
      expect(DateTime.parse(iso), local.toUtc());
      final listScroll = find.byKey(
        const PageStorageKey('transaction-history'),
      );
      final firstRow = find
          .descendant(of: list, matching: find.byType(ListTile))
          .first;
      final viewport = tester.getRect(listScroll);
      expect(viewport.right, tester.getRect(detail).left);
      expect(tester.getRect(firstRow).right, viewport.right - 16);
      expect(tester.getRect(firstRow).left, viewport.left + 16);
      final scrollbars = find.bySubtype<RawScrollbar>();
      expect(find.descendant(of: list, matching: scrollbars), findsNothing);
      expect(find.descendant(of: detail, matching: scrollbars), findsNothing);
      final scroll = find.descendant(
        of: detail,
        matching: find.byType(ListView),
      );
      final fields = find
          .descendant(of: scroll, matching: find.byType(Column))
          .first;
      expect(tester.getSize(scroll).width, tester.getSize(detail).width);
      expect(tester.getSize(scroll).width, greaterThan(752));
      expect(tester.getSize(fields).width, 720);
      expect(tester.getRect(fields).left, tester.getRect(scroll).left + 16);
      expect(find.byType(DetailPanePlaceholder), findsNothing);
      expect(
        find.descendant(of: detail, matching: find.text('BlockhashNotFound')),
        findsOneWidget,
      );
      final selected = find.ancestor(
        of: find.descendant(of: list, matching: find.text('memo 1')),
        matching: find.byType(ListTile),
      );
      expect(tester.widget<ListTile>(selected).selected, isTrue);
      final avatar = find.descendant(
        of: selected,
        matching: find.byType(CircleAvatar),
      );
      final colors = Theme.of(tester.element(selected)).colorScheme;
      expect(tester.getSize(avatar), const Size.square(36));
      expect(
        tester.widget<CircleAvatar>(avatar).backgroundColor,
        colors.errorContainer,
      );
      final cross = find.descendant(
        of: avatar,
        matching: find.byIcon(Icons.close),
      );
      expect(
        IconTheme.of(tester.element(cross)).color,
        colors.onErrorContainer,
      );
      await tester.tap(
        find.descendant(of: list, matching: find.text('memo 2')),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: detail, matching: find.text('memo 2')),
        findsOneWidget,
      );
      expect(tester.widget<ListTile>(selected).selected, isFalse);
      expect(
        IconTheme.of(tester.element(cross)).color,
        colors.onErrorContainer,
      );

      // At this window width the rail leaves less than 840dp for History.
      tester.view.physicalSize = const Size(870, 840);
      await tester.pumpAndSettle();
      expect(list, findsNothing);
      expect(detail, findsOneWidget);
      expect(find.descendant(of: detail, matching: scrollbars), findsOneWidget);
      expect(tester.getSize(fields).width, tester.getSize(scroll).width - 32);
      expect(tester.getSize(fields).width, greaterThan(720));
      tester.view.physicalSize = const Size(390, 840);
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.text('Signature'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(list, findsOneWidget);
      expect(detail, findsNothing);
      await tester.tap(find.text('memo 1'));
      await tester.pumpAndSettle();
      tester.view.physicalSize = const Size(1600, 840);
      await tester.pumpAndSettle();
      expect(tester.widget<ListTile>(selected).selected, isTrue);
      expect(
        find.descendant(of: detail, matching: find.text('memo 1')),
        findsOneWidget,
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(DetailPanePlaceholder), findsOneWidget);
      expect(mainnet.heads, hasLength(1));
      expect(mainnet.pages, hasLength(1));
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets('keeps the list scroll position when returning from detail', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 740);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await openHistory(tester);
    mainnet.heads.single.add(window(List.generate(30, (i) => 30 - i)));
    await tester.pumpAndSettle();
    final scroll = find.descendant(
      of: find.byType(TransactionHistoryView),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('memo 16'),
      250,
      scrollable: scroll,
    );
    await tester.pumpAndSettle();
    final offset = tester.state<ScrollableState>(scroll).position.pixels;
    expect(offset, greaterThan(0));
    await tester.tap(find.text('memo 16'));
    await tester.pumpAndSettle();
    expect(find.byType(TransactionDetailView), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(tester.state<ScrollableState>(scroll).position.pixels, offset);
    expect(find.text('memo 16').hitTestable(), findsOneWidget);
    expect(mainnet.heads, hasLength(1));
  });

  testWidgets(
    'new signatures and older pages merge without losing rows or resubscribing',
    (tester) async {
      await openHistory(tester);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      mainnet.heads.single.add(window([3, 2], hasOlder: true));
      await tester.pumpAndSettle();
      expect(find.text(entry(3).signature.toBase58()), findsOneWidget);
      await tester.tap(find.text('Load older'));
      await tester.pump();
      expect(mainnet.cursors, [entry(2).signature]);
      mainnet.heads.single.add(window([4, 3, 2], hasOlder: true));
      await tester.pump();
      mainnet.pages.single.complete(window([2, 1]));
      await tester.pumpAndSettle();
      for (final id in [4, 3, 2, 1]) {
        expect(find.text('memo $id'), findsOneWidget);
      }
      expect(
        tester.getTopLeft(find.text('memo 4')).dy,
        lessThan(tester.getTopLeft(find.text('memo 1')).dy),
      );
      expect(find.text('Slot 1'), findsNothing);
      expect(find.text('Failed · Finalized'), findsOneWidget);
      expect(find.text('Succeeded · Finalized'), findsNWidgets(3));
      expect(find.text('Load older'), findsNothing);
      expect(mainnet.heads, hasLength(1));
    },
  );

  testWidgets(
    'handles initial failure, empty history, refresh recovery and an older-page retry',
    (tester) async {
      await openHistory(tester);
      final failure = TransactionHistoryReadFailed(Exception('offline'));
      mainnet.heads.single.addError(failure);
      await tester.pump();
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      await tester.pump();
      mainnet.heads.last.add(window([]));
      await tester.pumpAndSettle();
      expect(find.text('No transactions.'), findsOneWidget);
      final page = window([3], hasOlder: true);
      mainnet.heads.last.add(page);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Load older'));
      mainnet.pages.single.completeError(failure);
      await tester.pump();
      await tester.pump();
      final loadingOlder = find.byType(CircularProgressIndicator);
      expect(loadingOlder, findsOneWidget);
      expect(
        tester.getTopLeft(loadingOlder).dy,
        greaterThan(tester.getBottomLeft(find.text('memo 3')).dy),
      );
      expect(find.text('memo 3'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      mainnet.pages.last.complete(window([2], hasOlder: true));
      await tester.pumpAndSettle();
      expect(mainnet.cursors, [entry(3).signature, entry(3).signature]);
      mainnet.heads.last.addError(failure);
      await tester.pump();
      await tester.pump();
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.text('memo 2'), findsOneWidget);
      expect(find.text('memo 3'), findsOneWidget);
      mainnet.heads.last.add(page);
      await tester.pumpAndSettle();
      expect(find.byType(LinearProgressIndicator), findsNothing);
      await tester.tap(find.text('Load older'));
      expect(mainnet.cursors.last, entry(2).signature);
      mainnet.pages.last.complete(window([]));
      await tester.pumpAndSettle();
      expect(find.text('Load older'), findsNothing);
      expect(find.text('memo 2'), findsOneWidget);
    },
  );

  testWidgets('cancels a pending page retry when the owner changes', (
    tester,
  ) async {
    await openHistory(tester);
    mainnet.heads.single.add(window([3], hasOlder: true));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Load older'));
    mainnet.pages.single.completeError(
      TransactionHistoryReadFailed(Exception()),
    );
    await tester.pump();
    await tester.pump();
    expect(mainnet.cursors, [entry(3).signature]);

    await container
        .read(currentWalletAccountAddressProvider.notifier)
        .select(second);
    await tester.pump();
    await tester.pump();
    mainnet.heads.last.add(window([3], hasOlder: true));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(mainnet.cursors, [entry(3).signature]);
    expect(find.text('Load older'), findsOneWidget);
  });

  testWidgets('ignores an older page when its live boundary is replaced', (
    tester,
  ) async {
    await openHistory(tester);
    mainnet.heads.single.add(window([5, 3], hasOlder: true));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Load older'));
    mainnet.heads.single.add(window([5, 4], hasOlder: true));
    await tester.pumpAndSettle();
    mainnet.pages.single.complete(window([2]));
    await tester.pumpAndSettle();
    expect(find.text('memo 2'), findsNothing);
    expect(find.text('memo 3'), findsNothing);
    await tester.tap(find.text('Load older'));
    expect(mainnet.cursors.last, entry(4).signature);
    mainnet.pages.last.complete(window([1]));
    await tester.pumpAndSettle();
    expect(find.text('memo 1'), findsOneWidget);
  });

  testWidgets(
    'replaces history when the address, cluster or endpoint changes, ignoring pending pages',
    (tester) async {
      await openHistory(tester);
      mainnet.heads.single.add(window([2], hasOlder: true));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Load older'));
      await container
          .read(currentWalletAccountAddressProvider.notifier)
          .select(second);
      await tester.pump();
      await tester.pump();
      expect(mainnet.addresses, [first, second]);
      expect(mainnet.heads.first.hasListener, isFalse);
      mainnet.pages.single.complete(window([1]));
      mainnet.heads.last.add(window([4]));
      await tester.pumpAndSettle();
      expect(find.text('memo 1'), findsNothing);
      expect(find.text('memo 2'), findsNothing);
      expect(find.text('memo 4'), findsOneWidget);

      await container
          .read(networkRepositoryProvider)
          .saveEndpoint(Cluster.devnet, Cluster.mainnet.defaultEndpoint);
      await tester.pumpAndSettle();
      expect(mainnet.heads.length, 2);
      await container
          .read(currentClusterProvider.notifier)
          .select(Cluster.devnet);
      await tester.pump();
      await tester.pump();
      expect(find.text('memo 4'), findsNothing);
      expect(mainnet.addresses, [first, second, second]);
      mainnet.heads.last.add(window([5]));
      await tester.pumpAndSettle();
      await container
          .read(networkRepositoryProvider)
          .saveEndpoint(
            Cluster.devnet,
            RpcEndpoint(Uri.https('custom.test', '/rpc')),
          );
      await tester.pump();
      await tester.pump();
      expect(find.text('memo 5'), findsNothing);
      expect(custom.addresses, [second]);
      custom.heads.single.add(window([]));
      await tester.pumpAndSettle();
      expect(find.text('No transactions.'), findsOneWidget);
    },
  );
}
