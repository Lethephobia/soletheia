use crate::application::storage::KeypairStoreError;

#[derive(Debug, PartialEq, Eq, thiserror::Error)]
pub enum PrivateKeyWalletAccountKeyImporterError {
    #[error("invalid Solana keypair")]
    InvalidPrivateKey,

    #[error(transparent)]
    Store(#[from] KeypairStoreError),

    #[error("unsupported platform")]
    UnsupportedPlatform,
}
