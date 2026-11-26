#[derive(Debug, thiserror::Error)]
pub enum MnemonicEntropyGeneratorError {
    #[error("could not obtain randomness from the operating system")]
    Randomness,
}
