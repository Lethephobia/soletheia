use crate::application::account::AccountAddress;
use crate::application::transaction::{
    SignableTransaction, TransactionSignerError, TransactionSigningResult,
};

pub fn sign_transaction(
    transaction: SignableTransaction,
    signers: Vec<AccountAddress>,
) -> Result<TransactionSigningResult, TransactionSignerError> {
    #[cfg(any(target_os = "ios", target_os = "macos"))]
    {
        use crate::application::transaction::TransactionSigner;
        use crate::infrastructure::keychain::storage::KeychainKeypairStore;
        use crate::infrastructure::solana::transaction::SolanaTransactionSigner;

        SolanaTransactionSigner::new(KeychainKeypairStore).sign(&transaction, &signers)
    }
    #[cfg(not(any(target_os = "ios", target_os = "macos")))]
    {
        let _ = (transaction, signers);
        Err(TransactionSignerError::UnsupportedPlatform)
    }
}
