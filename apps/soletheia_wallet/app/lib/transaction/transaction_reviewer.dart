import 'package:application/transaction.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'blockhash_reader.dart';
import 'transaction_builder.dart';
import 'transaction_simulator.dart';
import 'transfer_checked_destination_resolver.dart';

part 'transaction_reviewer.g.dart';

@riverpod
TransactionReviewer transactionReviewer(Ref ref) {
  return DefaultTransactionReviewer(
    destinationResolver: ref.watch(transferCheckedDestinationResolverProvider),
    blockhashReader: ref.watch(blockhashReaderProvider),
    builder: ref.watch(transactionBuilderProvider),
    simulator: ref.watch(transactionSimulatorProvider),
    configResolver: DefaultTransactionConfigResolver(),
    draftResolver: const DefaultTransactionDraftResolver(),
  );
}
