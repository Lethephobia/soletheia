use crate::application::mnemonic::{
    MnemonicEntropy, MnemonicEntropyGenerator, MnemonicEntropyGeneratorError, MnemonicWordCount,
};

pub struct GetrandomMnemonicEntropyGenerator;

impl MnemonicEntropyGenerator for GetrandomMnemonicEntropyGenerator {
    fn generate(
        &self,
        word_count: MnemonicWordCount,
    ) -> Result<MnemonicEntropy, MnemonicEntropyGeneratorError> {
        MnemonicEntropy::try_fill(word_count, ::getrandom::fill)
            .map_err(|_| MnemonicEntropyGeneratorError::Randomness)
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use MnemonicWordCount::*;

    #[test]
    fn generates_entropy_of_the_requested_size() {
        for (count, size) in [
            (Words12, 16),
            (Words15, 20),
            (Words18, 24),
            (Words21, 28),
            (Words24, 32),
        ] {
            let entropy = GetrandomMnemonicEntropyGenerator.generate(count).unwrap();
            assert_eq!(entropy.value().len(), size);
        }
    }
}
