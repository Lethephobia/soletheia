import 'package:application/network.dart';
import 'package:application/transaction.dart';

import '../json_rpc_exception.dart';
import '../json_rpc_method.dart';
import 'transaction_execution_error_decoder.dart';
import 'transaction_rpc_decoder.dart';

class GetSignatureStatuses extends JsonRpcMethod<TransactionConfirmation?> {
  const GetSignatureStatuses(this.signature) : super('getSignatureStatuses');

  final TransactionSignature signature;

  @override
  List<Object?> get params => [
    [signature.toBase58()],
    {'searchTransactionHistory': true},
  ];

  @override
  Object? decodeEnvelope(String source) {
    return TransactionRpcDecoder.decodeEnvelope(source);
  }

  @override
  TransactionConfirmation? decodeResult(Object? json) {
    if (json case {'value': [null]}) return null;
    if (json case {
      'value': [
        {
          'slot': final int slot,
          'confirmationStatus': final status,
          'err': final err,
        },
      ],
    }) {
      return TransactionConfirmation(
        slot: Slot(slot),
        confirmationStatus: switch (status) {
          'processed' => TransactionConfirmationStatus.processed,
          'confirmed' => TransactionConfirmationStatus.confirmed,
          'finalized' => TransactionConfirmationStatus.finalized,
          null => null,
          _ => throw const JsonRpcInvalidResponse(),
        },
        err: TransactionExecutionErrorDecoder.decode(err),
      );
    }
    throw const JsonRpcInvalidResponse();
  }
}
