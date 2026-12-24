use crate::application::{
    mnemonic::{MnemonicEntropy, MnemonicWordCount},
    vanity::VanityAddressPattern,
};

#[flutter_rust_bridge::frb(non_opaque)]
pub enum MnemonicWalletAccountCreationMode {
    Random(MnemonicWordCount),
    Entropy(MnemonicEntropy),
    Vanity {
        word_count: MnemonicWordCount,
        pattern: VanityAddressPattern,
    },
}
