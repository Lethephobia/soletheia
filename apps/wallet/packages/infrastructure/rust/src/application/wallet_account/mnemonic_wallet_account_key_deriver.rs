use super::MnemonicWalletAccountKeyDeriverError;
use crate::application::account::AccountAddress;
use crate::application::{
    keypair::DerivationPath, mnemonic::MnemonicPassphrase, storage::MnemonicId,
};

pub trait MnemonicWalletAccountKeyDeriver {
    /// Verifies the passphrase against an existing account before saving a new keypair.
    fn derive(
        &self,
        mnemonic_id: MnemonicId,
        passphrase: &MnemonicPassphrase,
        existing_address: AccountAddress,
        existing_path: &DerivationPath,
        new_path: &DerivationPath,
    ) -> Result<AccountAddress, MnemonicWalletAccountKeyDeriverError>;
}
