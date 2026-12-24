import 'package:application/network.dart';

import '../json_rpc_exception.dart';
import '../json_rpc_subscription.dart';

class SlotSubscribe extends JsonRpcSubscription<SlotInfo> {
  const SlotSubscribe() : super('slotSubscribe');

  @override
  SlotInfo decodeNotification(Object? json) {
    if (json case {
      'slot': final int slot,
      'parent': final int parent,
      'root': final int root,
    }) {
      return SlotInfo(slot: Slot(slot), parent: Slot(parent), root: Slot(root));
    }
    throw const JsonRpcInvalidResponse();
  }
}
