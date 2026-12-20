import 'package:application/token.dart';

import '../json_rpc_exception.dart';
import '../json_rpc_integer.dart';

abstract final class TransactionRpcDecoder {
  static List<Lamports>? balances(Object? raw, {int? accountCount}) {
    if (raw == null) return null;
    if (raw is! List<Object?> ||
        accountCount != null && raw.isNotEmpty && raw.length != accountCount) {
      throw const JsonRpcInvalidResponse();
    }
    return [
      for (final value in raw) Lamports(JsonRpcInteger.unsigned(value, 64)),
    ];
  }
}
