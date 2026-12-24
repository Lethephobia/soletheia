import 'transaction_confirmation.dart';
import 'transaction_signature.dart';

abstract interface class TransactionConfirmationReader {
  /// Returns the latest known status, including historical transactions.
  Future<TransactionConfirmation?> fetchBySignature(
    TransactionSignature signature,
  );

  /// Watches the signature until finalized, including failed executions.
  /// A null value means the node currently has no status for this signature.
  Stream<TransactionConfirmation?> watchBySignature(
    TransactionSignature signature,
  );
}
