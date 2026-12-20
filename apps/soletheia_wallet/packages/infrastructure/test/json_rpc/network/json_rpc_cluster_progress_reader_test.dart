import 'dart:async';

import 'package:application/network.dart';
import 'package:infrastructure/rust.dart';
import 'package:test/test.dart';

import '../../support/cluster_progress_rpc_fixture.dart';

void main() {
  setUpAll(initializeRust);
  tearDownAll(RustLib.dispose);

  late ClusterProgressRpcFixture rpc;
  setUp(() => rpc = ClusterProgressRpcFixture());

  StreamIterator<ClusterProgress> watch({
    Duration refreshInterval = const Duration(days: 1),
  }) {
    final iterator = StreamIterator(
      rpc.reader(refreshInterval: refreshInterval).watch(),
    );
    addTearDown(iterator.cancel);
    return iterator;
  }

  Future<ClusterProgress> next(StreamIterator<ClusterProgress> iterator) async {
    expect(await iterator.moveNext(), isTrue);
    return iterator.current;
  }

  test('reads complete RPC snapshots on listen and uses the leader window across the epoch boundary', () async {
    final values = watch();
    expect(rpc.listening, isFalse);
    expect(rpc.requests, isEmpty);
    final first = await next(values);
    expect(rpc.listening, isTrue);
    expect(rpc.subscriptionRequest['method'], 'slotSubscribe');
    expect(rpc.subscriptionRequest['params'], isEmpty);
    expect(rpc.requests.first['params'], [
      {'commitment': 'processed'},
    ]);
    expect(rpc.requests.last['params'], [62, 4]);
    expect(first.slotInfo, isNull);
    expect(first.epochInfo.epoch, Epoch(BigInt.one));
    expect(first.epochInfo.absoluteSlot, Slot(62));
    expect(first.epochInfo.slotIndex, SlotIndex(30));
    expect(first.epochInfo.slotsInEpoch, SlotCount(32));
    expect(first.epochInfo.blockHeight, BlockHeight(BigInt.one << 63));
    expect(
      first.epochInfo.transactionCount,
      TransactionCount((BigInt.one << 64) - BigInt.one),
    );
    expect(first.epochSchedule.slotsPerEpoch, SlotCount(32));
    expect(first.epochSchedule.leaderScheduleSlotOffset, SlotCount(8));
    expect(first.epochSchedule.warmup, isFalse);
    expect(first.epochSchedule.firstNormalEpoch, Epoch(BigInt.zero));
    expect(first.epochSchedule.firstNormalSlot, Slot(0));
    expect(first.slotLeaders, {
      for (var slot = 62; slot <= 65; slot++)
        Slot(slot): ClusterProgressRpcFixture.leader(slot),
    });
    for (final slot in [63, 64, 65]) {
      rpc.notify(slot);
      final progress = await next(values);
      expect(
        progress.slotInfo,
        SlotInfo(
          slot: Slot(slot),
          parent: Slot(slot - 1),
          root: Slot(slot - 32),
        ),
      );
      expect(progress.currentEpoch, Epoch(BigInt.from(slot ~/ 32)));
      expect(progress.currentSlotIndex, SlotIndex(slot % 32));
      expect(progress.epochInfo, first.epochInfo);
      expect(progress.currentLeader, ClusterProgressRpcFixture.leader(slot));
    }
    expect(rpc.methods, ['getEpochInfo', 'getEpochSchedule', 'getSlotLeaders']);
    rpc.notify(64);
    rpc.notify(67);
    final afterJump = await next(values);
    expect(afterJump.currentSlot, Slot(67));
    expect(afterJump.currentLeader, ClusterProgressRpcFixture.leader(67));
    expect(rpc.methods.length, 4);
    expect(rpc.requests.last['params'], [67, 4]);
    await values.cancel();
    expect(rpc.listening, isFalse);
  });

  test('a late first slot acknowledgement keeps the epoch, a reconnect refreshes it', () async {
    final values = watch();
    await next(values);
    rpc.reconnect();
    rpc.notify(63);
    expect((await next(values)).currentSlot, Slot(63));
    expect(rpc.methods.where((m) => m == 'getEpochInfo'), hasLength(1));
    // The cached slot 62 is now below the minimum required by the notification.
    rpc.reconnect();
    await expectLater(
      values.moveNext(),
      throwsA(isA<ClusterProgressReadFailed>()),
    );
  });

  test('refills a partial window and leaves unavailable leaders unknown until resync', () async {
    rpc.leaderResponse = [ClusterProgressRpcFixture.leader(62).toBase58()];
    final values = watch();
    expect((await next(values)).slotLeaders, hasLength(1));
    rpc.leaderResponse = [];
    rpc.notify(63);
    expect((await next(values)).currentLeader, isNull);
    expect(rpc.requests.last['params'], [63, 4]);
    rpc.notify(64);
    expect((await next(values)).currentLeader, isNull);
    expect(rpc.methods.where((m) => m == 'getSlotLeaders'), hasLength(2));
    rpc.leaderResponse = null;
    rpc.epochInfo.addAll({'absoluteSlot': 64, 'epoch': 2, 'slotIndex': 0});
    rpc.epochInfo.remove('transactionCount');
    rpc.reconnect();
    final refreshed = await next(values);
    expect(refreshed.currentLeader, ClusterProgressRpcFixture.leader(64));
    expect(refreshed.epochInfo.transactionCount, isNull);
    expect(rpc.requests[rpc.requests.length - 2]['params'], [
      {'commitment': 'processed', 'minContextSlot': 64},
    ]);
    expect(rpc.methods.where((m) => m == 'getEpochSchedule'), hasLength(1));
  });

  test(
    'preserves a newer slot notification when an earlier HTTP read finishes',
    () async {
      final started = Completer<void>();
      final release = Completer<void>();
      rpc.beforeResponse = (method) async {
        if (method == 'getEpochInfo') {
          started.complete();
          await release.future;
        }
      };
      final values = watch();
      final pending = next(values);
      await started.future;
      rpc.notify(68);
      await Future<void>.delayed(Duration.zero);
      release.complete();
      final progress = await pending;
      expect(progress.currentSlot, Slot(68));
      expect(progress.epochInfo.absoluteSlot, Slot(62));
      expect(progress.currentLeader, ClusterProgressRpcFixture.leader(68));
      expect(rpc.requests.last['params'], [68, 4]);
    },
  );

  test('polls without WebSocket notifications and does not roll back a newer HTTP snapshot', () async {
    final values = watch(refreshInterval: const Duration(milliseconds: 50));
    await next(values);
    rpc.epochInfo['absoluteSlot'] = 65;
    rpc.epochInfo['epoch'] = 2;
    rpc.epochInfo['slotIndex'] = 1;
    rpc.epochInfo['transactionCount'] = null;
    final polled = await next(values);
    expect(polled.currentSlot, Slot(65));
    expect(polled.epochInfo.transactionCount, isNull);
    expect(polled.slotInfo, isNull);
    rpc.epochInfo['absoluteSlot'] = 60;
    expect(await next(values), polled);
    expect(rpc.methods.where((m) => m == 'getSlotLeaders'), hasLength(1));
    await values.cancel();
    final count = rpc.requests.length;
    await Future<void>.delayed(const Duration(milliseconds: 110));
    expect(rpc.requests.length, count);
  });

  test(
    'a failed refresh emits a typed error and an equal snapshot on recovery',
    () async {
      final results = StreamController<Object>();
      final subscription = rpc.reader().watch().listen(
        results.add,
        onError: (Object error, StackTrace _) => results.add(error),
      );
      final values = StreamIterator(results.stream);
      addTearDown(() async {
        await subscription.cancel();
        await values.cancel();
        await results.close();
      });
      expect(await values.moveNext(), isTrue);
      final first = values.current;
      rpc.reconnect();
      rpc.failingMethod = 'getEpochInfo';
      rpc.reconnect();
      expect(await values.moveNext(), isTrue);
      expect(values.current, isA<ClusterProgressReadFailed>());
      rpc.failingMethod = null;
      rpc.reconnect();
      expect(await values.moveNext(), isTrue);
      expect(values.current, first);
    },
  );

  test(
    'failed initial sync does not retry HTTP on every processed slot',
    () async {
      rpc.failingMethod = 'getEpochSchedule';
      final results = StreamController<Object>();
      final subscription = rpc.reader().watch().listen(
        results.add,
        onError: (Object error, StackTrace _) => results.add(error),
      );
      final values = StreamIterator(results.stream);
      addTearDown(() async {
        await subscription.cancel();
        await values.cancel();
        await results.close();
      });
      expect(await values.moveNext(), isTrue);
      expect(values.current, isA<ClusterProgressReadFailed>());
      rpc.notify(63);
      rpc.notify(64);
      await Future<void>.delayed(Duration.zero);
      expect(rpc.methods, ['getEpochInfo', 'getEpochSchedule']);
      rpc.failingMethod = null;
      rpc.epochInfo.addAll({'absoluteSlot': 64, 'epoch': 2, 'slotIndex': 0});
      rpc.reconnect();
      expect(await values.moveNext(), isTrue);
      expect((values.current as ClusterProgress).currentSlot, Slot(64));
    },
  );

  test('cancelling an in-flight read stops subsequent requests', () async {
    final started = Completer<void>();
    final release = Completer<void>();
    rpc.beforeResponse = (method) async {
      started.complete();
      await release.future;
    };
    final subscription = rpc.reader().watch().listen(
      (_) => fail('delivered after cancellation'),
    );
    await started.future;
    await subscription.cancel();
    release.complete();
    await Future<void>.delayed(Duration.zero);
    expect(rpc.listening, isFalse);
    expect(rpc.methods, ['getEpochInfo']);
  });

  test(
    'malformed or out-of-range protocol values produce a reader exception',
    () async {
      for (final transactionCount in ['unknown', BigInt.one << 64, -1]) {
        rpc.epochInfo['transactionCount'] = transactionCount;
        await expectLater(
          rpc.reader().watch().first,
          throwsA(isA<ClusterProgressReadFailed>()),
        );
      }
      rpc.epochInfo['transactionCount'] = 1;
      rpc.leaderResponse = ['あ'];
      await expectLater(
        rpc.reader().watch().first,
        throwsA(isA<ClusterProgressReadFailed>()),
      );
    },
  );
}
