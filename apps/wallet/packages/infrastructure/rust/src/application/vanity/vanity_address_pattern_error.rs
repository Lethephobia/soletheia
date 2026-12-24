#[derive(Debug, PartialEq, Eq, thiserror::Error)]
pub enum VanityAddressPatternError {
    #[error("a vanity pattern needs a prefix or suffix")]
    Empty,

    #[error("a vanity prefix or suffix cannot exceed 44 characters")]
    TooLong,

    #[error("a vanity prefix or suffix must contain only Base58 characters")]
    InvalidCharacters,
}
