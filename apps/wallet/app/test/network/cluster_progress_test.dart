import 'dart:async';

import 'package:application/network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soletheia/network.dart';

import '../support/test_cluster_selection_store.dart';

void main() {
  test(
    'replaces the watch when either the endpoint or cluster changes',
    () async {
      final endpoints = StreamController<Map<Cluster, RpcEndpoint>>();
      final first = RpcEndpoint(Uri.https('first.example'));
      final second = RpcEndpoint(Uri.https('second.example'));
      final readers = <RpcEndpoint, _RecordingReader>{};
      final container = ProviderContainer.test(
        overrides: [
          clusterSelectionStoreProvider.overrideWithValue(
            TestClusterSelectionStore()..cluster = Cluster.devnet,
          ),
          rpcEndpointsProvider.overrideWith((ref) => endpoints.stream),
          clusterProgressReaderProvider.overrideWith((ref) {
            final endpoint = ref.watch(currentRpcEndpointProvider).requireValue;
            return readers.putIfAbsent(endpoint, _RecordingReader.new);
          }),
        ],
      );
      addTearDown(endpoints.close);
      final progress = container.listen(
        clusterProgressProvider.future,
        (_, _) {},
      );
      final initial = progress.read();
      endpoints.add({Cluster.devnet: first, Cluster.testnet: second});
      await initial;
      expect(readers[first]!.watches, 1);

      endpoints.add({Cluster.devnet: second, Cluster.testnet: second});
      await Future<void>.delayed(Duration.zero);
      await progress.read();
      expect(readers[first]!.cancellations, 1);
      expect(readers[second]!.watches, 1);

      await container
          .read(currentClusterProvider.notifier)
          .select(Cluster.testnet);
      await progress.read();
      expect(readers[second]!.watches, 2);
      expect(readers[second]!.cancellations, 1);

      progress.close();
      await container.pump();
      expect(readers[second]!.cancellations, 2);
    },
  );
}

class _RecordingReader implements ClusterProgressReader {
  int watches = 0;
  int cancellations = 0;

  @override
  Stream<ClusterProgress> watch() {
    watches++;
    final progress = ClusterProgress(
      epochInfo: EpochInfo(
        epoch: Epoch(BigInt.zero),
        absoluteSlot: Slot(watches),
        slotIndex: SlotIndex(watches),
        slotsInEpoch: SlotCount(32),
        blockHeight: BlockHeight(BigInt.one),
        transactionCount: null,
      ),
      epochSchedule: EpochSchedule(
        slotsPerEpoch: SlotCount(32),
        leaderScheduleSlotOffset: SlotCount(32),
        warmup: false,
        firstNormalEpoch: Epoch(BigInt.zero),
        firstNormalSlot: Slot(0),
      ),
      slotInfo: null,
      slotLeaders: {},
    );
    final controller = StreamController<ClusterProgress>(
      onCancel: () => cancellations++,
    );
    controller.add(progress);
    return controller.stream;
  }
}
