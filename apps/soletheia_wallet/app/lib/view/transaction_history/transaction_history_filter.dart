import 'package:application/account.dart';
import 'package:application/token.dart';

final class TransactionHistoryFilter {
  const TransactionHistoryFilter(this.owner, {this.token});

  final AccountAddress owner;
  final ({TokenAccountAddress address, MintAccountAddress mint})? token;

  AccountAddress get address => token?.address.value ?? owner;
}
