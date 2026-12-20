import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../retry/no_retry.dart';
import '../../transaction/transfer_checked_destination_resolver.dart';
import '../transaction_creation/transaction_creation_view_model.dart';

part 'planned_token_accounts.g.dart';

@Riverpod(retry: noRetry)
Future<Map<TokenAccountAddress, CreateIdempotentInstructionDraft>>
plannedTokenAccounts(
  Ref ref,
  int? index,
) {
  final instructions =
      ref.watch(transactionCreationViewModelProvider).value?.instructions ??
      const <InstructionDraft>[];
  return ref
      .watch(transferCheckedDestinationResolverProvider)
      .planned(instructions.take(index ?? instructions.length));
}
