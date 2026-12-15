import 'package:application/transaction.dart';

import '../json_rpc_exception.dart';
import '../json_rpc_subscription.dart';
import 'transaction_execution_error_decoder.dart';

class SignatureSubscription
    extends JsonRpcSubscription<TransactionExecutionError?> {
  const SignatureSubscription(this.signature, {required this.commitment})
    : super('signatureSubscribe');

  final TransactionSignature signature;
  final TransactionConfirmationStatus commitment;

  @override
  List<Object?> get params => [
    signature.toBase58(),
    {'commitment': commitment.name},
  ];

  @override
  TransactionExecutionError? decodeNotification(Object? json) {
    if (json case {'context': {'slot': int()}, 'value': {'err': final err}}) {
      return TransactionExecutionErrorDecoder.decode(err);
    }
    throw const JsonRpcInvalidResponse();
  }
}
