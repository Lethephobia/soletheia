import 'package:application/account.dart';
import 'package:application/network.dart';

import '../json_rpc_exception.dart';
import '../json_rpc_subscription.dart';

class LogsSubscription extends JsonRpcSubscription<Slot> {
  const LogsSubscription(this.address, {required this.commitment})
    : super('logsSubscribe');

  final AccountAddress address;
  final String commitment;

  @override
  List<Object?> get params {
    return [
      {
        'mentions': [address.toBase58()],
      },
      {'commitment': commitment},
    ];
  }

  @override
  Slot decodeNotification(Object? json) {
    if (json case {'context': {'slot': final int slot}}) {
      return Slot(slot);
    }
    throw const JsonRpcInvalidResponse();
  }
}
