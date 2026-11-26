#[derive(Debug, thiserror::Error)]
#[error("invalid entropy length: {actual_bytes} bytes")]
pub struct MnemonicGeneratorError {
    pub actual_bytes: usize,
}
