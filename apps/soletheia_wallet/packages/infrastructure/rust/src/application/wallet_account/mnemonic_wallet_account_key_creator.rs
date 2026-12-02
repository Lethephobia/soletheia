use super::{
    MnemonicWalletAccount, MnemonicWalletAccountCreationMode, MnemonicWalletAccountKeyCreatorError,
};
use crate::application::{
    keypair::DerivationPath,
    mnemonic::{MnemonicPassphrase, MnemonicWordlist},
    vanity::VanitySearchControl,
};

pub trait MnemonicWalletAccountKeyCreator {
    /// Returns the address and mnemonic ID after both secrets have been saved.
    fn create(
        &self,
        wordlist: MnemonicWordlist,
        mode: MnemonicWalletAccountCreationMode,
        passphrase: &MnemonicPassphrase,
        derivation_path: &DerivationPath,
        search: &VanitySearchControl,
    ) -> Result<MnemonicWalletAccount, MnemonicWalletAccountKeyCreatorError>;
}
