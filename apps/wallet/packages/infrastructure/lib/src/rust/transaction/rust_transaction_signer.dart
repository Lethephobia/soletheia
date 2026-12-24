import 'package:application/account.dart';
import 'package:application/transaction.dart';

import '../../rust_bridge/api/transaction/sign_transaction.dart' as rust;
import '../../rust_bridge/application/account/account_address.dart' as rust;
import '../../rust_bridge/application/storage/keypair_store_load_error.dart'
    as rust;
import '../../rust_bridge/application/transaction/signable_transaction.dart'
    as rust;
import '../../rust_bridge/application/transaction/transaction_signer_error.dart'
    as rust;
import '../../rust_bridge/application/transaction/transaction_signing_result.dart'
    as rust;
import '../../rust_bridge/lib.dart' as rust;

final class RustTransactionSigner implements TransactionSigner {
  const RustTransactionSigner();

  @override
  Future<TransactionSigningResult> sign({
    required SignableTransaction transaction,
    required List<AccountAddress> signers,
  }) async {
    try {
      final result = await rust.signTransaction(
        transaction: rust.SignableTransaction(value: transaction.bytes),
        signers: [
          for (final signer in signers)
            rust.AccountAddress(value: rust.U8Array32(signer.bytes)),
        ],
      );
      return switch (result) {
        rust.TransactionSigningResult_Signable(:final field0) =>
          TransactionSigningResult.signable(SignableTransaction(field0.value)),
        rust.TransactionSigningResult_Signed(:final field0) =>
          TransactionSigningResult.signed(SignedTransaction(field0.value)),
      };
    } on rust.TransactionSignerError catch (error) {
      throw switch (error) {
        rust.TransactionSignerError_InvalidTransaction() =>
          const InvalidSignableTransaction(),
        rust.TransactionSignerError_InvalidSignature() =>
          const InvalidTransactionSignature(),
        rust.TransactionSignerError_AlreadySigned() =>
          const TransactionSignatureAlreadyPresent(),
        rust.TransactionSignerError_SignerMismatch() =>
          const TransactionSignerMismatch(),
        rust.TransactionSignerError_KeypairLoad(:final field0) =>
          switch (field0) {
            rust.KeypairStoreLoadError_Canceled() =>
              const TransactionSigningCanceled(),
            rust.KeypairStoreLoadError_NotFound() =>
              const TransactionSigningKeyNotFound(),
            rust.KeypairStoreLoadError_InvalidRecord() =>
              const InvalidTransactionSigningKey(),
            rust.KeypairStoreLoadError_Keychain(:final field0) =>
              TransactionSigningKeyStorageFailure(field0),
          },
        rust.TransactionSignerError_KeypairMismatch() =>
          const TransactionSigningKeyMismatch(),
        rust.TransactionSignerError_SigningFailed() => TransactionSigningFailed(
          error,
        ),
        rust.TransactionSignerError_UnsupportedPlatform() =>
          const TransactionSigningUnsupported(),
      };
    }
  }
}
