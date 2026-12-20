import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'transaction_account_item.freezed.dart';

@freezed
abstract class TransactionAccountItem with _$TransactionAccountItem {
  const factory TransactionAccountItem({
    required TransactionAccountIndex index,
    @Default(false) bool isPrevious,
    TransactionTokenBalanceChange? tokenChange,
    @Default(TokenDisplayInfo()) TokenDisplayInfo tokenInfo,
    ({Lamports before, Lamports after})? solChange,
  }) = _TransactionAccountItem;
}
