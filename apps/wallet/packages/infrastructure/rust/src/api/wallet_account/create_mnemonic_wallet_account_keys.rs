use crate::application::{
    keypair::DerivationPath,
    mnemonic::{MnemonicPassphrase, MnemonicWordlist},
    vanity::VanitySearchControl,
    wallet_account::{
        MnemonicWalletAccount, MnemonicWalletAccountCreationMode,
        MnemonicWalletAccountKeyCreatorError,
    },
};

pub fn create_mnemonic_wallet_account_keys(
    wordlist: MnemonicWordlist,
    mode: MnemonicWalletAccountCreationMode,
    passphrase: MnemonicPassphrase,
    derivation_path: DerivationPath,
    search: &VanitySearchControl,
) -> Result<MnemonicWalletAccount, MnemonicWalletAccountKeyCreatorError> {
    #[cfg(any(target_os = "ios", target_os = "macos"))]
    {
        use crate::application::wallet_account::{
            DefaultMnemonicWalletAccountKeyCreator, MnemonicWalletAccountKeyCreator,
        };
        DefaultMnemonicWalletAccountKeyCreator::default().create(
            wordlist,
            mode,
            &passphrase,
            &derivation_path,
            search,
        )
    }

    #[cfg(not(any(target_os = "ios", target_os = "macos")))]
    {
        let _ = (wordlist, mode, passphrase, derivation_path, search);
        Err(MnemonicWalletAccountKeyCreatorError::UnsupportedPlatform)
    }
}
