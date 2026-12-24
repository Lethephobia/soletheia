#[derive(Debug, PartialEq, Eq, thiserror::Error)]
pub enum KeypairJsonEncoderError {
    #[error("invalid keypair")]
    InvalidKeypair,

    #[error("the keypair does not match the requested account")]
    AddressMismatch,

    #[error("could not encode the keypair")]
    EncodingFailed,
}
