use crate::application::{
    keypair::KeypairDeriverError,
    mnemonic::{MnemonicEntropyGeneratorError, MnemonicGeneratorError},
    storage::{KeypairStoreError, MnemonicId, MnemonicStoreError},
};

#[derive(Debug, thiserror::Error)]
pub enum MnemonicWalletAccountKeyCreatorError {
    #[error("account creation requires Apple Keychain")]
    UnsupportedPlatform,

    #[error("vanity search cancelled")]
    VanitySearchCancelled,

    #[error(transparent)]
    EntropyGeneration(#[from] MnemonicEntropyGeneratorError),

    #[error(transparent)]
    MnemonicGeneration(#[from] MnemonicGeneratorError),

    #[error(transparent)]
    KeypairDerivation(#[from] KeypairDeriverError),

    #[error("could not save mnemonic: {0}")]
    MnemonicStorage(#[source] MnemonicStoreError),

    #[error("could not save keypair: {0}")]
    KeypairStorage(#[source] KeypairStoreError),

    #[error("could not save keypair ({save}) or remove its new mnemonic ({cleanup})")]
    MnemonicCleanup {
        id: MnemonicId,
        save: KeypairStoreError,
        cleanup: MnemonicStoreError,
    },
}

impl From<super::MnemonicWalletAccountKeyWriterError> for MnemonicWalletAccountKeyCreatorError {
    fn from(error: super::MnemonicWalletAccountKeyWriterError) -> Self {
        use super::MnemonicWalletAccountKeyWriterError as E;
        match error {
            E::MnemonicStorage(error) => Self::MnemonicStorage(error),
            E::KeypairStorage(error) => Self::KeypairStorage(error),
            E::MnemonicCleanup { id, save, cleanup } => Self::MnemonicCleanup { id, save, cleanup },
        }
    }
}
