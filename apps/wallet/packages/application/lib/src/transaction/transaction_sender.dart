import '../network/slot.dart';
import 'signed_transaction.dart';
import 'transaction_signature.dart';

abstract interface class TransactionSender {
  /// Submits a fully signed transaction and returns its signature on acceptance.
  ///
  /// Use the blockhash lookup's context slot as [minContextSlot].
  /// Confirmation and execution status must be checked separately.
  Future<TransactionSignature> send(
    SignedTransaction transaction, {
    required Slot minContextSlot,
  });
}
