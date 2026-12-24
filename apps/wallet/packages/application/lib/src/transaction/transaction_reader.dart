import 'transaction.dart';
import 'transaction_signature.dart';

abstract interface class TransactionReader {
  /// Returns null if this RPC node cannot find the transaction at the
  /// requested commitment. A failed transaction still has a result.
  Future<Transaction?> fetchBySignature(TransactionSignature signature);

  /// Waits for the confirmed transaction, then completes. Emits null only
  /// when the node still cannot find it after a bounded wait.
  Stream<Transaction?> watchBySignature(TransactionSignature signature);
}
