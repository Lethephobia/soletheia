use crate::application::account::AccountAddress;
use crate::application::storage::MnemonicId;

#[derive(Debug, PartialEq, Eq)]
pub struct MnemonicWalletAccount {
    pub address: AccountAddress,
    pub mnemonic_id: MnemonicId,
}
