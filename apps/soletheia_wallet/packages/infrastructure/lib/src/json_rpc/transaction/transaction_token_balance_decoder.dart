import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:application/transaction.dart';

import '../json_rpc_exception.dart';

abstract final class TransactionTokenBalanceDecoder {
  static final _unsigned = RegExp(r'^[0-9]+$');

  static List<TransactionTokenBalance>? decode(Object? raw, int accountCount) {
    if (raw == null) return null;
    if (raw is! List<Object?>) throw const JsonRpcInvalidResponse();
    final balances = <TransactionTokenBalance>[];
    final indices = <int>{};
    for (final item in raw) {
      if (item
          case {
            'accountIndex': final int index,
            'mint': final String mint,
            'uiTokenAmount': {
              'amount': final String digits,
              'decimals': final int decimals,
            },
          }
          when index >= 0 &&
              index < accountCount &&
              indices.add(index) &&
              decimals >= 0 &&
              decimals <= 255 &&
              _unsigned.hasMatch(digits)) {
        final amount = BigInt.parse(digits);
        if (amount.bitLength > 64) throw const JsonRpcInvalidResponse();
        balances.add(
          TransactionTokenBalance(
            accountIndex: TransactionAccountIndex(index),
            mint: MintAccountAddress(AccountAddress.fromBase58(mint)),
            owner: switch (item['owner']) {
              null || '' => null,
              final String address => AccountAddress.fromBase58(address),
              _ => throw const JsonRpcInvalidResponse(),
            },
            amount: TokenAmount(amount),
            decimals: TokenDecimals(decimals),
          ),
        );
      } else {
        throw const JsonRpcInvalidResponse();
      }
    }
    return balances;
  }
}
