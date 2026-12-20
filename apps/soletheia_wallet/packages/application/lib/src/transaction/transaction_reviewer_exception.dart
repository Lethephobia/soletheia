import 'blockhash_reader_exception.dart';
import 'instruction_index.dart';
import 'transaction_builder_exception.dart';
import 'transaction_config_resolver_exception.dart';
import 'transaction_draft_resolver_exception.dart';
import 'transaction_simulation.dart';
import 'transaction_simulator_exception.dart';
import 'transfer_checked_destination_resolver_exception.dart';

sealed class TransactionReviewerException implements Exception {
  const TransactionReviewerException();
}

final class InvalidReviewDestination extends TransactionReviewerException {
  const InvalidReviewDestination(this.index);

  final InstructionIndex index;
}

final class TransactionReviewDestinationFailed
    extends TransactionReviewerException {
  const TransactionReviewDestinationFailed(this.cause);

  final TransferCheckedDestinationResolverException cause;
}

final class TransactionReviewBlockhashFailed
    extends TransactionReviewerException {
  const TransactionReviewBlockhashFailed(this.cause);

  final BlockhashReaderException cause;
}

final class TransactionReviewBuildFailed extends TransactionReviewerException {
  const TransactionReviewBuildFailed(this.cause);

  final TransactionBuilderException cause;
}

final class TransactionReviewSimulationFailed
    extends TransactionReviewerException {
  const TransactionReviewSimulationFailed(this.cause);

  final TransactionSimulatorException cause;
}

final class TransactionReviewExecutionFailed
    extends TransactionReviewerException {
  const TransactionReviewExecutionFailed(this.simulation);

  final TransactionSimulation simulation;
}

final class TransactionReviewConfigFailed extends TransactionReviewerException {
  const TransactionReviewConfigFailed(this.cause);

  final TransactionConfigResolverException cause;
}

final class TransactionReviewDraftFailed extends TransactionReviewerException {
  const TransactionReviewDraftFailed(this.cause);

  final TransactionDraftResolverException cause;
}

final class MissingReviewFee extends TransactionReviewerException {
  const MissingReviewFee();
}

final class InvalidReviewBalances extends TransactionReviewerException {
  const InvalidReviewBalances();
}

final class ReviewMaxAmountChanged extends TransactionReviewerException {
  const ReviewMaxAmountChanged();
}
