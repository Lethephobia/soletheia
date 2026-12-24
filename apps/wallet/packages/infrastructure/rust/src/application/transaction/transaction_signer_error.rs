use crate::application::storage::KeypairStoreLoadError;
use std::error::Error;

#[derive(Debug, thiserror::Error)]
#[flutter_rust_bridge::frb(non_opaque)]
pub enum TransactionSignerError {
    #[error("expected a valid v1 transaction")]
    InvalidTransaction,

    #[error("an existing signature does not match the transaction message")]
    InvalidSignature,

    #[error("a requested signer has already signed the transaction")]
    AlreadySigned,

    #[error("expected one or more distinct required signer addresses")]
    SignerMismatch,

    #[error("could not load the signing keypair: {0}")]
    KeypairLoad(#[from] KeypairStoreLoadError),

    #[error("the stored keypair does not match the signer address")]
    KeypairMismatch,

    #[error("could not sign the transaction")]
    SigningFailed(#[source] Box<dyn Error + Send + Sync>),

    #[error("signing is not supported on this platform")]
    UnsupportedPlatform,
}
