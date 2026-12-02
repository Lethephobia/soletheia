use crate::application::{
    account::AccountAddress, storage::MnemonicId, wallet_account::WalletAccountKeyDeleterError,
};

pub fn delete_wallet_account_keys(
    address: AccountAddress,
    unused_mnemonic: Option<MnemonicId>,
) -> Result<(), WalletAccountKeyDeleterError> {
    #[cfg(any(target_os = "ios", target_os = "macos"))]
    {
        use crate::application::wallet_account::{
            DefaultWalletAccountKeyDeleter, WalletAccountKeyDeleter,
        };
        DefaultWalletAccountKeyDeleter::default().delete(address, unused_mnemonic)
    }

    #[cfg(not(any(target_os = "ios", target_os = "macos")))]
    {
        let _ = (address, unused_mnemonic);
        Err(WalletAccountKeyDeleterError::UnsupportedPlatform)
    }
}
