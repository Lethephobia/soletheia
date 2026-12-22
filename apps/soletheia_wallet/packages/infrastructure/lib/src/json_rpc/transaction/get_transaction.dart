import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:application/transaction.dart';

import '../json_rpc_exception.dart';
import '../json_rpc_integer.dart';
import '../json_rpc_method.dart';
import 'instruction_log_decoder.dart';
import 'transaction_account_decoder.dart';
import 'transaction_execution_error_decoder.dart';
import 'transaction_instruction_decoder.dart';
import 'transaction_rpc_decoder.dart';
import 'transaction_token_balance_decoder.dart';
import 'transaction_wire_size.dart';

class GetTransaction extends JsonRpcMethod<Transaction?> {
  const GetTransaction(this.signature) : super('getTransaction');

  final TransactionSignature signature;

  @override
  List<Object?> get params {
    return [
      signature.toBase58(),
      const {
        'commitment': 'confirmed',
        'encoding': 'json',
        'maxSupportedTransactionVersion': 1,
      },
    ];
  }

  static TransactionConfig? _config(Object? raw) {
    if (raw == null) return null;
    if (raw is! Map<String, Object?>) throw const JsonRpcInvalidResponse();
    final limit = raw['computeUnitLimit'];
    final loaded = raw['loadedAccountsDataSizeLimit'];
    final heap = raw['heapSize'];
    final fee = raw['priorityFee'];
    return TransactionConfig(
      computeUnitLimit: limit == null
          ? null
          : ComputeUnits(JsonRpcInteger.unsigned(limit, 32)),
      loadedAccountsDataSizeLimit: loaded == null
          ? null
          : TransactionByteSize(
              JsonRpcInteger.unsigned(loaded, 32).toInt(),
            ),
      heapSize: heap == null
          ? null
          : TransactionByteSize(
              JsonRpcInteger.unsigned(heap, 32).toInt(),
            ),
      priorityFee: fee == null
          ? null
          : Lamports(JsonRpcInteger.unsigned(fee, 64)),
    );
  }

  @override
  Transaction? decodeResult(Object? json) {
    if (json == null) return null;
    if (json case {
      'slot': final int slot,
      'version': final version,
      'transaction': {
        'signatures': final List<Object?> encoded,
        'message': final Map<String, Object?> message,
      },
      'meta': final Map<String, Object?>? meta,
    }) {
      final format = switch (version) {
        'legacy' => TransactionVersion.legacy,
        0 => TransactionVersion.v0,
        1 => TransactionVersion.v1,
        final int value when value > 1 =>
          throw const UnsupportedTransactionVersion(),
        _ => throw const JsonRpcInvalidResponse(),
      };
      if (encoded.isEmpty ||
          encoded.length > TransactionAccountIndex.maxValue ||
          encoded.first != signature.toBase58()) {
        throw const JsonRpcInvalidResponse();
      }
      final signatures = [
        signature,
        for (final value in encoded.skip(1))
          if (value is String)
            TransactionSignature.fromBase58(value)
          else
            throw const JsonRpcInvalidResponse(),
      ];
      final blockhash = message['recentBlockhash'];
      if (blockhash is! String) throw const JsonRpcInvalidResponse();
      final config = format == TransactionVersion.v1
          ? _config(message['transactionConfig'])
          : null;
      final accounts = TransactionAccountDecoder.decode(
        message: message,
        signatureCount: signatures.length,
        version: format,
        loadedAddresses: meta?['loadedAddresses'],
      );
      final decoder = TransactionInstructionDecoder(accounts.length);
      final instructions = decoder.decode(message['instructions']);
      final inner = decoder.decodeInner(
        meta?['innerInstructions'],
        instructions.length,
      );
      final logs = switch (meta?['logMessages']) {
        final List<Object?> lines when lines.every((line) => line is String) =>
          lines.cast<String>(),
        _ => null,
      };
      final trace = InstructionLogDecoder.decode(
        logs,
        accounts,
        instructions,
        inner,
      );
      return Transaction(
        version: format,
        recentBlockhash: Blockhash.fromBase58(blockhash),
        serializedSize: TransactionWireSize.calculate(
          version: format,
          signatureCount: signatures.length,
          staticKeyCount: (message['accountKeys'] as List<Object?>).length,
          instructions: instructions,
          config: config,
          addressTableLookups: message['addressTableLookups'] as List<Object?>?,
        ),
        transactionConfig: config,
        slot: Slot(slot),
        blockTime: switch (json['blockTime']) {
          null => null,
          final int seconds => BlockTime.fromUnixSeconds(seconds),
          _ => throw const JsonRpcInvalidResponse(),
        },
        signatures: signatures,
        accounts: accounts,
        instructions: instructions,
        meta: switch (meta) {
          null => null,
          {'fee': final fee, 'err': final err} => TransactionMeta(
            fee: Lamports(JsonRpcInteger.unsigned(fee, 64)),
            computeUnitsConsumed: switch (meta['computeUnitsConsumed']) {
              final units? => ComputeUnits(
                JsonRpcInteger.unsigned(units, 64),
              ),
              null => null,
            },
            costUnits: switch (meta['costUnits']) {
              final units? => CostUnits(
                JsonRpcInteger.unsigned(units, 64),
              ),
              null => null,
            },
            preBalances: TransactionRpcDecoder.balances(
              meta['preBalances'],
              accountCount: accounts.length,
            ),
            postBalances: TransactionRpcDecoder.balances(
              meta['postBalances'],
              accountCount: accounts.length,
            ),
            preTokenBalances: TransactionTokenBalanceDecoder.decode(
              meta['preTokenBalances'],
              accounts.length,
            ),
            postTokenBalances: TransactionTokenBalanceDecoder.decode(
              meta['postTokenBalances'],
              accounts.length,
            ),
            logMessages: logs,
            instructionLogRanges: trace.ranges,
            instructionComputeUnits: trace.computeUnits,
            err: TransactionExecutionErrorDecoder.decode(err),
            innerInstructions: inner,
          ),
          _ => throw const JsonRpcInvalidResponse(),
        },
      );
    }
    throw const JsonRpcInvalidResponse();
  }
}
