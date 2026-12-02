use crate::application::{
    account::AccountAddress, keypair::DerivationPath, mnemonic::MnemonicPassphrase,
    storage::MnemonicId, wallet_account::MnemonicWalletAccountKeyDeriverError,
};

pub fn derive_mnemonic_wallet_account_keys(
    mnemonic_id: MnemonicId,
    passphrase: MnemonicPassphrase,
    existing_address: AccountAddress,
    existing_path: DerivationPath,
    new_path: DerivationPath,
) -> Result<AccountAddress, MnemonicWalletAccountKeyDeriverError> {
    #[cfg(any(target_os = "ios", target_os = "macos"))]
    {
        use crate::application::wallet_account::{
            DefaultMnemonicWalletAccountKeyDeriver, MnemonicWalletAccountKeyDeriver,
        };
        DefaultMnemonicWalletAccountKeyDeriver::default().derive(
            mnemonic_id,
            &passphrase,
            existing_address,
            &existing_path,
            &new_path,
        )
    }

    #[cfg(not(any(target_os = "ios", target_os = "macos")))]
    {
        let _ = (
            mnemonic_id,
            passphrase,
            existing_address,
            existing_path,
            new_path,
        );
        Err(MnemonicWalletAccountKeyDeriverError::UnsupportedPlatform)
    }
}
