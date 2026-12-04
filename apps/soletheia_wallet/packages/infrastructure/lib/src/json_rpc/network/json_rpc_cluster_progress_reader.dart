import 'package:application/account.dart';
import 'package:application/network.dart';

import '../json_rpc_client.dart';
import '../json_rpc_subscription_event.dart';
import '../json_rpc_watch.dart';
import '../json_rpc_web_socket_client.dart';
import 'get_epoch_info.dart';
import 'get_epoch_schedule.dart';
import 'get_slot_leaders.dart';
import 'json_rpc_cluster_progress_reader_config.dart';
import 'slot_subscribe.dart';

class JsonRpcClusterProgressReader implements ClusterProgressReader {
  const JsonRpcClusterProgressReader({
    required this.client,
    required this.webSocketClient,
    this.config = const JsonRpcClusterProgressReaderConfig(),
  });

  final JsonRpcClient client;
  final JsonRpcWebSocketClient webSocketClient;
  final JsonRpcClusterProgressReaderConfig config;

  @override
  Stream<ClusterProgress> watch() {
    EpochInfo? epochInfo;
    EpochSchedule? epochSchedule;
    SlotInfo? slotInfo;
    Slot? unavailableLeadersFrom;
    Map<Slot, AccountAddress> leaders = const {};
    var waitingForSync = false;
    var cancelled = false;

    const subscription = SlotSubscribe();
    final events = webSocketClient
        .subscribe({subscription.method: subscription})
        .where((event) {
          if (event case JsonRpcNotification(:final result)) {
            final previous = slotInfo;
            if (previous != null && result.slot.isBefore(previous.slot)) {
              return false;
            }
            // While the initial HTTP snapshot is unavailable, only a reconnect or
            // a scheduled refresh should retry it, even if many slots arrive.
            if (waitingForSync) {
              slotInfo = result;
              return false;
            }
          }
          return true;
        });

    return JsonRpcWatch<ClusterProgress>(
      refreshInterval: config.refreshInterval,
    ).watch(
      events: events,
      onNotification: (_, notification) => slotInfo = notification,
      onCancel: () => cancelled = true,
      read: ({required refreshAll}) async {
        try {
          var info = epochInfo;
          if (refreshAll || info == null) {
            final observed = (await client.call(
              GetEpochInfo(minContextSlot: slotInfo?.slot),
            )).result;
            if (info == null ||
                !observed.absoluteSlot.isBefore(info.absoluteSlot)) {
              info = epochInfo = observed;
            }
          }
          if (cancelled) throw const ClusterProgressReadFailed();
          final schedule = epochSchedule ??= (await client.call(
            const GetEpochSchedule(),
          )).result;
          waitingForSync = false;

          final notified = slotInfo?.slot;
          final slot = notified != null && info.absoluteSlot.isBefore(notified)
              ? notified
              : info.absoluteSlot;
          final unavailableFrom = unavailableLeadersFrom;
          if (!leaders.containsKey(slot) &&
              (refreshAll ||
                  unavailableFrom == null ||
                  slot.value - unavailableFrom.value >=
                      config.leaderWindowSize)) {
            if (cancelled) throw const ClusterProgressReadFailed();
            // Empty or unavailable ranges are retried on the next full sync or window.
            unavailableLeadersFrom = slot;
            leaders = (await client.call(
              GetSlotLeaders(slot, config.leaderWindowSize),
            )).result;
            if (leaders.isNotEmpty) unavailableLeadersFrom = null;
          }
          return ClusterProgress(
            epochInfo: info,
            epochSchedule: schedule,
            slotInfo: slotInfo,
            slotLeaders: leaders,
          );
        } on Exception {
          waitingForSync = epochInfo == null || epochSchedule == null;
          throw const ClusterProgressReadFailed();
        }
      },
    );
  }
}
