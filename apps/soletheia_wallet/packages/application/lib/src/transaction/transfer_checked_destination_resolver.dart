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

  /// Recognizes existing and planned token accounts before resolving owners.
  /// Returns an explicit off-curve rejection or null for other invalid inputs.
  Stream<TransferCheckedDestination?> watch({
    required AccountAddress input,
    required MintAccountAddress mint,
    required TokenProgram tokenProgram,
    required TokenAccountAddress source,
    required Map<TokenAccountAddress, CreateIdempotentInstructionDraft> planned,
  });

  /// Checks destination accounts against a fresh snapshot in execution order.
  Future<InstructionIndex?> firstInvalid(TransactionDraft draft);
}
