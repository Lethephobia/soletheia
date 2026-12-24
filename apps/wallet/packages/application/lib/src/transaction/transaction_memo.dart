import 'package:freezed_annotation/freezed_annotation.dart';

part 'transaction_memo.freezed.dart';

/// The text of one Memo instruction, without RPC formatting.
@Freezed(copyWith: false)
sealed class TransactionMemo with _$TransactionMemo {
  const factory TransactionMemo(String value) = _TransactionMemo;
}
