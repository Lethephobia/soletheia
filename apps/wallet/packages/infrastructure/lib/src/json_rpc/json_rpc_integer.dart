import 'json_rpc_exception.dart';

abstract final class JsonRpcInteger {
  static BigInt read(Object? value) {
    return switch (value) {
      final int number => BigInt.from(number),
      final BigInt number => number,
      _ => throw const JsonRpcInvalidResponse(),
    };
  }

  static BigInt unsigned(Object? value, int bits) {
    final number = read(value);
    if (number.isNegative || number.bitLength > bits) {
      throw const JsonRpcInvalidResponse();
    }
    return number;
  }
}
