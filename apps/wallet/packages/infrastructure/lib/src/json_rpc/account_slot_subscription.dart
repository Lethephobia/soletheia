import 'json_rpc_exception.dart';
import 'json_rpc_subscription.dart';

class AccountSlotSubscription extends JsonRpcSubscription<int> {
  const AccountSlotSubscription.account(this.owner, {required this.commitment})
    : super('accountSubscribe');

  final String owner;
  final String commitment;

  @override
  List<Object?> get params => [
    owner,
    {
      'commitment': commitment,
      'encoding': 'base64',
      'dataSlice': {'offset': 0, 'length': 0},
    },
  ];

  @override
  int decodeNotification(Object? json) {
    if (json case {'context': {'slot': final int slot}} when slot >= 0) {
      return slot;
    }
    throw const JsonRpcInvalidResponse();
  }
}
