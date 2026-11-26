use super::{Mnemonic, MnemonicEntropy, MnemonicGeneratorError, MnemonicWordlist};

pub trait MnemonicGenerator {
    fn generate(
        &self,
        wordlist: MnemonicWordlist,
        entropy: &MnemonicEntropy,
    ) -> Result<Mnemonic, MnemonicGeneratorError>;
}
