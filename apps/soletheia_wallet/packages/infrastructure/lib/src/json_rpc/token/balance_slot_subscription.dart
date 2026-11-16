import '../json_rpc_exception.dart';
import '../json_rpc_subscription.dart';

class BalanceSlotSubscription extends JsonRpcSubscription<int> {
  const BalanceSlotSubscription.account(this.owner, {required this.commitment})
    : programId = null,
      super('accountSubscribe');
  const BalanceSlotSubscription.program(
    this.owner, {
    required String this.programId,
    required this.commitment,
  }) : super('programSubscribe');

  final String owner;
  final String? programId;
  final String commitment;

  @override
  List<Object?> get params {
    return [
      programId ?? owner,
      {
        'commitment': commitment,
        'encoding': 'base64',
        'dataSlice': {'offset': 0, 'length': 0},
        if (programId != null)
          'filters': [
            {
              'memcmp': {'offset': 32, 'bytes': owner},
            },
          ],
      },
    ];
  }

  @override
  int decodeNotification(Object? json) {
    if (json case {'context': {'slot': final int slot}} when slot >= 0) {
      return slot;
    }
    throw const JsonRpcInvalidResponse();
  }
}
