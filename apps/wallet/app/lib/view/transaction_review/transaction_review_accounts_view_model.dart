import 'package:application/transaction.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../transaction/transaction_account_items.dart';
import 'transaction_review_account.dart';

part 'transaction_review_accounts_view_model.g.dart';

@riverpod
List<TransactionReviewAccount> transactionReviewAccountsViewModel(
  Ref ref,
  TransactionReview review,
) {
  final accounts = review.built.accounts;
  final simulation = review.simulation;
  final items = transactionAccountItems(ref, accounts, simulation);
  // Newly initialized accounts are absent from the live cluster at review time.
  final before = simulation.preTokenBalances
      ?.map((balance) => balance.accountIndex)
      .toSet();
  final createdTokens = {
    for (final balance
        in simulation.postTokenBalances ?? const <TransactionTokenBalance>[])
      if (before != null && !before.contains(balance.accountIndex))
        balance.accountIndex: balance,
  };
  final destinations = review.draft.instructions
      .whereType<TransferSolInstructionDraft>()
      .map((instruction) => instruction.destination)
      .toSet();
  return [
    for (final item in items)
      TransactionReviewAccount(
        account: accounts[item.index.value],
        item: item,
        createdToken: createdTokens[item.index],
        createdSystem:
            item.solChange?.before.value == BigInt.zero &&
            !createdTokens.containsKey(item.index) &&
            destinations.contains(accounts[item.index.value].pubkey),
      ),
  ];
}
