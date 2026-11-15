use crate::application::storage::KeypairStoreLoadError;

#[derive(Debug, PartialEq, Eq, thiserror::Error)]
pub enum PrivateKeyExporterError {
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

impl From<KeypairStoreLoadError> for PrivateKeyExporterError {
    fn from(error: KeypairStoreLoadError) -> Self {
        match error {
            KeypairStoreLoadError::Canceled => Self::Canceled,
            KeypairStoreLoadError::NotFound => Self::NotFound,
            KeypairStoreLoadError::InvalidRecord => Self::InvalidRecord,
            KeypairStoreLoadError::Keychain(status) => Self::Keychain(status),
        }
    }
}
