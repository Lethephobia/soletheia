import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:application/transaction.dart';

import '../json_rpc_exception.dart';
import '../json_rpc_method.dart';
import 'transaction_account_decoder.dart';
import 'transaction_execution_error_decoder.dart';
import 'transaction_instruction_decoder.dart';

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
      final accounts = TransactionAccountDecoder.decode(
        message: message,
        signatureCount: signatures.length,
        version: format,
        loadedAddresses: meta?['loadedAddresses'],
      );
      final decoder = TransactionInstructionDecoder(accounts.length);
      final instructions = decoder.decode(message['instructions']);
      return Transaction(
        version: format,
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
          {'fee': final int fee, 'err': final err} => TransactionMeta(
            fee: Lamports(BigInt.from(fee)),
            err: TransactionExecutionErrorDecoder.decode(err),
            innerInstructions: decoder.decodeInner(
              meta['innerInstructions'],
              instructions.length,
            ),
          ),
          _ => throw const JsonRpcInvalidResponse(),
        },
      );
    }
    throw const JsonRpcInvalidResponse();
  }
}
