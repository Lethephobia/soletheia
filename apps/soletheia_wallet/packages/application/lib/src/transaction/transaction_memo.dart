import 'package:freezed_annotation/freezed_annotation.dart';

part 'transaction_memo.freezed.dart';

/// The memo text reported by the RPC, including any length prefixes.
@Freezed(copyWith: false)
sealed class TransactionMemo with _$TransactionMemo {
  const factory TransactionMemo(String value) = _TransactionMemo;
}
