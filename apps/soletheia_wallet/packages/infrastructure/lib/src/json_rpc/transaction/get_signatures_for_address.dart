import 'package:application/account.dart';
import 'package:application/network.dart';
import 'package:application/transaction.dart';

import '../json_rpc_exception.dart';
import '../json_rpc_method.dart';
import 'transaction_execution_error_decoder.dart';

class GetSignaturesForAddress
    extends JsonRpcMethod<List<TransactionHistoryEntry>> {
  const GetSignaturesForAddress(
    this.address, {
    required this.commitment,
    required this.limit,
    this.before,
    this.until,
    this.minContextSlot,
  }) : super('getSignaturesForAddress');

  final AccountAddress address;
  final String commitment;
  final int limit;
  final TransactionSignature? before;
  final TransactionSignature? until;
  final Slot? minContextSlot;

  @override
  List<Object?> get params {
    return [
      address.toBase58(),
      {
        'commitment': commitment,
        'limit': limit,
        if (before != null) 'before': before!.toBase58(),
        if (until != null) 'until': until!.toBase58(),
        if (minContextSlot case final slot?) 'minContextSlot': slot.value,
      },
    ];
  }

  @override
  List<TransactionHistoryEntry> decodeResult(Object? json) {
    if (json is! List<Object?> || json.length > limit) {
      throw const JsonRpcInvalidResponse();
    }
    return json.map(_decodeEntry).toList(growable: false);
  }

  static TransactionHistoryEntry _decodeEntry(Object? json) {
    if (json case {
      'signature': final String signature,
      'slot': final int slot,
      'err': final err,
    }) {
      final memo = json['memo'];
      final blockTime = json['blockTime'];
      final index = json['transactionIndex'];
      if ((memo != null && memo is! String) ||
          (blockTime != null && blockTime is! int) ||
          (index != null && index is! int)) {
        throw const JsonRpcInvalidResponse();
      }
      final status = switch (json['confirmationStatus']) {
        null => null,
        'processed' => TransactionConfirmationStatus.processed,
        'confirmed' => TransactionConfirmationStatus.confirmed,
        'finalized' => TransactionConfirmationStatus.finalized,
        _ => throw const JsonRpcInvalidResponse(),
      };
      return TransactionHistoryEntry(
        signature: TransactionSignature.fromBase58(signature),
        slot: Slot(slot),
        err: TransactionExecutionErrorDecoder.decode(err),
        memo: memo is String ? TransactionMemo(memo) : null,
        blockTime: blockTime is int
            ? BlockTime.fromUnixSeconds(blockTime)
            : null,
        confirmationStatus: status,
        transactionIndex: index is int ? TransactionIndex(index) : null,
      );
    }
    throw const JsonRpcInvalidResponse();
  }
}
