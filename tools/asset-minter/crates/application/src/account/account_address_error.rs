use thiserror::Error;

#[derive(Debug, Error, Eq, PartialEq)]
pub enum AccountAddressError {
    #[error("account address must be encoded in base58")]
    InvalidBase58,

    #[error("account address must decode to 32 bytes")]
    InvalidLength,
}
