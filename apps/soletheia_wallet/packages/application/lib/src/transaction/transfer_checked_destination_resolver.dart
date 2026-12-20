import '../account/account_address.dart';
import '../token/mint_account_address.dart';
import '../token/token_account_address.dart';
import '../token/token_program.dart';
import 'instruction_draft.dart';
import 'instruction_index.dart';
import 'transaction_draft.dart';
import 'transfer_checked_destination.dart';

abstract interface class TransferCheckedDestinationResolver {
  /// Only include instructions that execute before the transfer being edited.
  Future<Map<TokenAccountAddress, CreateIdempotentInstructionDraft>> planned(
    Iterable<InstructionDraft> instructions,
  );

  /// Emits null for an invalid destination. A missing address must be explicitly
  /// selected as an owner unless an earlier instruction creates that account.
  Stream<TransferCheckedDestination?> watch({
    required AccountAddress input,
    required bool asOwner,
    required MintAccountAddress mint,
    required TokenProgram tokenProgram,
    required TokenAccountAddress source,
    required Map<TokenAccountAddress, CreateIdempotentInstructionDraft> planned,
  });

  /// Checks destination accounts against a fresh snapshot in execution order.
  Future<InstructionIndex?> firstInvalid(TransactionDraft draft);
}
