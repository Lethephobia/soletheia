import 'dart:convert';

import 'package:application/account.dart';
import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:application/transaction.dart';

import '../json_rpc_exception.dart';
import '../json_rpc_method.dart';
import 'transaction_execution_error_decoder.dart';
import 'transaction_rpc_decoder.dart';
import 'transaction_token_balance_decoder.dart';

class SimulateTransaction extends JsonRpcMethod<TransactionSimulation> {
  const SimulateTransaction(this.transaction, {required this.minContextSlot})
    : super('simulateTransaction');

  final UnsignedTransaction transaction;
  final Slot minContextSlot;

  @override
  List<Object?> get params {
    return [
      base64Encode(transaction.bytes),
      {
        'encoding': 'base64',
        'commitment': 'confirmed',
        'sigVerify': false,
        'replaceRecentBlockhash': false,
        'minContextSlot': minContextSlot.value,
      },
    ];
  }

  @override
  Object? decodeEnvelope(String source) {
    return TransactionRpcDecoder.decodeEnvelope(source);
  }

  @override
  TransactionSimulation decodeResult(Object? json) {
    if (json
        case {
          'context': {'slot': final int slot},
          'value': final Map<String, Object?> value,
        }
        when slot >= minContextSlot.value && value.containsKey('err')) {
      final before = TransactionRpcDecoder.balances(value['preBalances']);
      final after = TransactionRpcDecoder.balances(value['postBalances']);
      const maxAccounts = TransactionAccountIndex.maxValue + 1;
      if ((before != null && before.length > maxAccounts) ||
          (after != null && after.length > maxAccounts) ||
          (before != null && after != null && before.length != after.length)) {
        throw const JsonRpcInvalidResponse();
      }
      final accountCount = before?.length ?? after?.length ?? maxAccounts;
      return TransactionSimulation(
        contextSlot: Slot(slot),
        err: TransactionExecutionErrorDecoder.decode(value['err']),
        logs: switch (value['logs']) {
          null => null,
          final List<Object?> lines
              when lines.every((line) => line is String) =>
            lines.cast<String>(),
          _ => throw const JsonRpcInvalidResponse(),
        },
        unitsConsumed: switch (value['unitsConsumed']) {
          null => null,
          final units => ComputeUnits(
            TransactionRpcDecoder.unsigned(units, 64),
          ),
        },
        loadedAccountsDataSize: switch (value['loadedAccountsDataSize']) {
          null => null,
          final size => TransactionByteSize(
            TransactionRpcDecoder.unsigned(size, 32).toInt(),
          ),
        },
        fee: switch (value['fee']) {
          null => null,
          final fee => Lamports(TransactionRpcDecoder.unsigned(fee, 64)),
        },
        returnData: switch (value['returnData']) {
          null => null,
          {
            'programId': final String programId,
            'data': [final String data, 'base64'],
          } =>
            TransactionReturnData(
              programId: AccountAddress.fromBase58(programId),
              data: base64Decode(data),
            ),
          _ => throw const JsonRpcInvalidResponse(),
        },
        preBalances: before,
        postBalances: after,
        preTokenBalances: TransactionTokenBalanceDecoder.decode(
          value['preTokenBalances'],
          accountCount,
        ),
        postTokenBalances: TransactionTokenBalanceDecoder.decode(
          value['postTokenBalances'],
          accountCount,
        ),
      );
    }
    throw const JsonRpcInvalidResponse();
  }
}
