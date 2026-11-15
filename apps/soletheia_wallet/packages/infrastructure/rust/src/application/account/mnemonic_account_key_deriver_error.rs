use crate::application::{
    keypair::KeypairDeriverError,
    storage::{KeypairStoreError, SecretExportError},
};

#[derive(Debug, thiserror::Error)]
pub enum MnemonicAccountKeyDeriverError {
    #[error("account derivation requires Apple Keychain")]
    UnsupportedPlatform,
    #[error("could not load mnemonic: {0}")]
    MnemonicLoad(#[from] SecretExportError),
    #[error(transparent)]
    KeypairDerivation(#[from] KeypairDeriverError),
    #[error("the derived address does not match the existing account")]
    AddressMismatch,
    #[error("could not save keypair: {0}")]
    KeypairStorage(#[from] KeypairStoreError),
}
