import '../network/block_height.dart';
import 'transaction_signature.dart';
import 'transaction_submission_status.dart';

abstract interface class TransactionSubmissionTracker {
  /// Tracks a submitted transaction until finalization or blockhash expiration.
  /// Use the height returned with the blockhash in the signed message.
  Stream<TransactionSubmissionStatus> watch(
    TransactionSignature signature, {
    required BlockHeight lastValidBlockHeight,
  });
}
