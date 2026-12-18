import '../account/account_address.dart';
import 'instruction_index.dart';

sealed class TransactionDraftResolverException implements Exception {
  const TransactionDraftResolverException();
}

final class DuplicateMaxTransfer extends TransactionDraftResolverException {
  const DuplicateMaxTransfer(this.source);

  final AccountAddress source;
}

final class MaxTransferToSelf extends TransactionDraftResolverException {
  const MaxTransferToSelf(this.source);

  final AccountAddress source;
}

final class MissingMaxTransferBalance
    extends TransactionDraftResolverException {
  const MissingMaxTransferBalance(this.source);

  final AccountAddress source;
}

final class MissingAccountCreationCost
    extends TransactionDraftResolverException {
  const MissingAccountCreationCost(this.index);

  final InstructionIndex index;
}

final class InsufficientMaxTransferBalance
    extends TransactionDraftResolverException {
  const InsufficientMaxTransferBalance(this.source);

  final AccountAddress source;
}
