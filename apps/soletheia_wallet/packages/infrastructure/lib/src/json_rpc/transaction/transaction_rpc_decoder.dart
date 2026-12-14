import 'package:application/token.dart';
import 'package:solana_kit_rpc_spec_types/solana_kit_rpc_spec_types.dart'
    show parseJsonWithBigInts;

import '../json_rpc_exception.dart';

abstract final class TransactionRpcDecoder {
  static Object? decodeEnvelope(String source) {
    return _nativeInts(parseJsonWithBigInts(source));
  }

  // Keep ordinary indices compatible with the compiled-message decoders while
  // preserving large u64 amounts that Dart's default JSON decoder rounds.
  static Object? _nativeInts(Object? value) {
    return switch (value) {
      final BigInt number when number.isValidInt => number.toInt(),
      final List<Object?> values => values.map(_nativeInts).toList(),
      final Map<String, Object?> fields => fields.map(
        (key, value) => MapEntry(key, _nativeInts(value)),
      ),
      _ => value,
    };
  }

  static BigInt unsigned(Object? value, int bits) {
    final number = switch (value) {
      final int number => BigInt.from(number),
      final BigInt number => number,
      _ => throw const JsonRpcInvalidResponse(),
    };
    if (number.isNegative || number.bitLength > bits) {
      throw const JsonRpcInvalidResponse();
    }
    return number;
  }

  static List<Lamports>? balances(Object? raw, {int? accountCount}) {
    if (raw == null) return null;
    if (raw is! List<Object?> ||
        accountCount != null && raw.isNotEmpty && raw.length != accountCount) {
      throw const JsonRpcInvalidResponse();
    }
    return [for (final value in raw) Lamports(unsigned(value, 64))];
  }
}
