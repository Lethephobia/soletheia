import 'package:application/account.dart';
import 'package:application/token.dart';

import '../json_rpc_exception.dart';
import '../json_rpc_subscription.dart';

class TokenAccountSubscription
    extends JsonRpcSubscription<({int slot, AccountAddress? address})> {
  const TokenAccountSubscription(
    this.owner,
    this.program, {
    required this.commitment,
  }) : super('programSubscribe');

  final String owner;
  final TokenProgram program;
  final String commitment;

  @override
  List<Object?> get params => [
    program.programId,
    {
      'commitment': commitment,
      'encoding': 'base64',
      'dataSlice': {'offset': 0, 'length': 0},
      'filters': [
        {
          'memcmp': {'offset': 32, 'bytes': owner},
        },
      ],
    },
  ];

  @override
  ({int slot, AccountAddress? address}) decodeNotification(Object? json) {
    if (json case {'context': {'slot': final int slot}} when slot >= 0) {
      final address = switch (json) {
        {'value': {'pubkey': final String key}} => AccountAddress.tryParse(key),
        _ => null,
      };
      return (slot: slot, address: address);
    }
    throw const JsonRpcInvalidResponse();
  }
}
