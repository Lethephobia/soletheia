import 'dart:convert';

import 'package:application/network.dart';
import 'package:application/transaction.dart';

import '../json_rpc_exception.dart';
import '../json_rpc_method.dart';

class SendTransaction extends JsonRpcMethod<TransactionSignature> {
  const SendTransaction(this.transaction, {required this.minContextSlot})
    : super('sendTransaction');

  final SignedTransaction transaction;
  final Slot minContextSlot;

  @override
  List<Object?> get params {
    return [
      base64Encode(transaction.bytes),
      {
        'encoding': 'base64',
        'skipPreflight': false,
        'preflightCommitment': 'confirmed',
        'minContextSlot': minContextSlot.value,
      },
    ];
  }

  @override
  TransactionSignature decodeResult(Object? json) {
    if (json is! String) {
      throw const JsonRpcInvalidResponse();
    }
    return TransactionSignature.fromBase58(json);
  }
}
