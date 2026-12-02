import 'dart:convert';

import 'package:application/account.dart';
import 'package:application/network.dart';
import 'package:application/transaction.dart';

import '../json_rpc_exception.dart';
import '../json_rpc_method.dart';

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
        err: _decodeError(err),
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

  static TransactionExecutionError? _decodeError(Object? raw) {
    if (raw == null) return null;
    if (raw is String) return TransactionExecutionError.transaction(raw);
    if (raw is! Map<String, Object?> || raw.length != 1) {
      throw const JsonRpcInvalidResponse();
    }
    final variant = raw.entries.single;
    if (variant.key == 'InstructionError') {
      if (variant.value case [final int index, final error]) {
        final instructionIndex = InstructionIndex(index);
        if (error is String) {
          return TransactionExecutionError.instruction(
            instructionIndex: instructionIndex,
            kind: error,
          );
        }
        if (error is Map<String, Object?> && error.length == 1) {
          final detail = error.entries.single;
          if (detail.key == 'Custom') {
            final code = detail.value;
            if (code is! int) throw const JsonRpcInvalidResponse();
            return TransactionExecutionError.instruction(
              instructionIndex: instructionIndex,
              kind: detail.key,
              customCode: CustomProgramErrorCode(code),
            );
          }
          return TransactionExecutionError.instruction(
            instructionIndex: instructionIndex,
            kind: detail.key,
            detailsJson: jsonEncode(detail.value),
          );
        }
      }
      throw const JsonRpcInvalidResponse();
    }
    return TransactionExecutionError.transaction(
      variant.key,
      detailsJson: jsonEncode(variant.value),
    );
  }
}
