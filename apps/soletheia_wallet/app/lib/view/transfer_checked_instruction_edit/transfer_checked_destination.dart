import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../retry/no_retry.dart';
import '../../retry/watch_with_retry.dart';
import '../../transaction/transfer_checked_destination_resolver.dart';
import 'planned_token_accounts.dart';

part 'transfer_checked_destination.g.dart';

@Riverpod(retry: noRetry)
Stream<TransferCheckedDestination?> transferCheckedDestination(
  Ref ref, {
  required int? index,
  required AccountAddress input,
  required bool asOwner,
  required TokenAccountAddress source,
  required MintAccountAddress mint,
  required TokenProgram tokenProgram,
}) {
  final resolver = ref.watch(transferCheckedDestinationResolverProvider);
  final accounts = ref.watch(plannedTokenAccountsProvider(index).future);
  return accounts.asStream().asyncExpand((planned) {
    return watchWithRetry(() {
      return resolver.watch(
        input: input,
        asOwner: asOwner,
        source: source,
        mint: mint,
        tokenProgram: tokenProgram,
        planned: planned,
      );
    });
  });
}
