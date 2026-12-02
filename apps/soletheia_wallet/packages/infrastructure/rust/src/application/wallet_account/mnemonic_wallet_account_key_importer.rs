use super::{MnemonicWalletAccount, MnemonicWalletAccountKeyImporterError};
use crate::application::{keypair::DerivationPath, mnemonic::MnemonicPassphrase};

pub trait MnemonicWalletAccountKeyImporter {
    fn import(
        &self,
        phrase: &str,
        passphrase: &MnemonicPassphrase,
        derivation_path: &DerivationPath,
    ) -> Result<MnemonicWalletAccount, MnemonicWalletAccountKeyImporterError>;
}
