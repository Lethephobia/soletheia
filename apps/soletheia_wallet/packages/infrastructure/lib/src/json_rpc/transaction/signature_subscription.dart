import 'package:application/network.dart';
import 'package:application/transaction.dart';

import '../json_rpc_exception.dart';
import '../json_rpc_subscription.dart';

class SignatureSubscription extends JsonRpcSubscription<Slot> {
  const SignatureSubscription(this.signature) : super('signatureSubscribe');

  final TransactionSignature signature;

  @override
  List<Object?> get params => [
    signature.toBase58(),
    {'commitment': 'finalized'},
  ];

  @override
  Slot decodeNotification(Object? json) {
    if (json case {'context': {'slot': final int slot}, 'value': {'err': _}}) {
      return Slot(slot);
    }
    throw const JsonRpcInvalidResponse();
  }
}
