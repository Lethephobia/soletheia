use super::{MnemonicEntropy, MnemonicEntropyGeneratorError, MnemonicWordCount};

pub trait MnemonicEntropyGenerator {
    fn generate(
        &self,
        word_count: MnemonicWordCount,
    ) -> Result<MnemonicEntropy, MnemonicEntropyGeneratorError>;
}
