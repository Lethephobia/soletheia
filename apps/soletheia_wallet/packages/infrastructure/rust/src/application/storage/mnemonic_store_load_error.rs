#[derive(Debug, PartialEq, Eq, thiserror::Error)]
pub enum MnemonicStoreLoadError {
    #[error("authentication was canceled")]
    Canceled,

    #[error("the secret was not found")]
    NotFound,

    #[error("invalid or unsupported stored secret")]
    InvalidRecord,

    #[error("Keychain failed with OSStatus {0}")]
    Keychain(i32),
}
