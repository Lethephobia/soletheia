use crate::application::{
    account::{AccountAddress, MnemonicAccountKeyDeriverError},
    keypair::DerivationPath,
    mnemonic::MnemonicPassphrase,
    storage::MnemonicId,
};

pub fn derive_mnemonic_account_keys(
    mnemonic_id: MnemonicId,
    passphrase: MnemonicPassphrase,
    existing_address: AccountAddress,
    existing_path: DerivationPath,
    new_path: DerivationPath,
) -> Result<AccountAddress, MnemonicAccountKeyDeriverError> {
    #[cfg(any(target_os = "ios", target_os = "macos"))]
    {
        use crate::application::account::{
            DefaultMnemonicAccountKeyDeriver, MnemonicAccountKeyDeriver,
        };
        DefaultMnemonicAccountKeyDeriver::default().derive(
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
        Err(MnemonicAccountKeyDeriverError::UnsupportedPlatform)
    }
}
