use super::{MnemonicAccount, MnemonicAccountCreationMode, MnemonicAccountKeyCreatorError};
use crate::application::{
    keypair::DerivationPath,
    mnemonic::{MnemonicPassphrase, MnemonicWordlist},
};

pub trait MnemonicAccountKeyCreator {
    /// Returns the address and mnemonic ID after both secrets have been saved.
    fn create(
        &self,
        wordlist: MnemonicWordlist,
        mode: MnemonicAccountCreationMode,
        passphrase: &MnemonicPassphrase,
        derivation_path: &DerivationPath,
    ) -> Result<MnemonicAccount, MnemonicAccountKeyCreatorError>;
}
