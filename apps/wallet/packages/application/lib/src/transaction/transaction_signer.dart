import '../account/account_address.dart';
import 'signable_transaction.dart';
import 'transaction_signing_result.dart';

abstract interface class TransactionSigner {
  /// Adds signatures for a nonempty list of distinct, still-required signers.
  /// Existing signatures must verify against the original message.
  Future<TransactionSigningResult> sign({
    required SignableTransaction transaction,
    required List<AccountAddress> signers,
  });
}
