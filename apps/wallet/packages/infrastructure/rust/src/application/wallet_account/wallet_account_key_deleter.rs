use super::WalletAccountKeyDeleterError;
use crate::application::account::AccountAddress;
use crate::application::storage::MnemonicId;

pub trait WalletAccountKeyDeleter {
    fn delete(
        &self,
        address: AccountAddress,
        unused_mnemonic: Option<MnemonicId>,
    ) -> Result<(), WalletAccountKeyDeleterError>;
}
