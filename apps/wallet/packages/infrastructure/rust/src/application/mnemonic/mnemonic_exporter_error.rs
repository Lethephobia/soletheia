use crate::application::storage::MnemonicStoreLoadError;

#[derive(Debug, PartialEq, Eq, thiserror::Error)]
pub enum MnemonicExporterError {
    #[error("authentication was canceled")]
    Canceled,

    #[error("the secret was not found")]
    NotFound,

    #[error("invalid or unsupported stored secret")]
    InvalidRecord,

    #[error("Keychain failed with OSStatus {0}")]
    Keychain(i32),

    #[error("secret export is unavailable on this platform")]
    UnsupportedPlatform,
}

impl From<MnemonicStoreLoadError> for MnemonicExporterError {
    fn from(error: MnemonicStoreLoadError) -> Self {
        match error {
            MnemonicStoreLoadError::Canceled => Self::Canceled,
            MnemonicStoreLoadError::NotFound => Self::NotFound,
            MnemonicStoreLoadError::InvalidRecord => Self::InvalidRecord,
            MnemonicStoreLoadError::Keychain(status) => Self::Keychain(status),
        }
    }
}
