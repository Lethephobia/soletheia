use crate::application::{
    keypair::KeypairDeriverError,
    storage::{KeypairStoreError, MnemonicStoreLoadError},
};

#[derive(Debug, thiserror::Error)]
pub enum MnemonicWalletAccountKeyDeriverError {
    #[error("account derivation requires Apple Keychain")]
    UnsupportedPlatform,

    #[error("could not load mnemonic: {0}")]
    MnemonicLoad(#[from] MnemonicStoreLoadError),

    #[error(transparent)]
    KeypairDerivation(#[from] KeypairDeriverError),

    #[error("the derived address does not match the existing account")]
    AddressMismatch,

    #[error("could not save keypair: {0}")]
    KeypairStorage(#[from] KeypairStoreError),
}
