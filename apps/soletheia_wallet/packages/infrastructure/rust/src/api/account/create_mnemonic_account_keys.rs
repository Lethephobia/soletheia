use crate::application::{
    account::{MnemonicAccount, MnemonicAccountCreationMode, MnemonicAccountKeyCreatorError},
    keypair::DerivationPath,
    mnemonic::{MnemonicPassphrase, MnemonicWordlist},
    vanity::VanitySearchControl,
};

pub fn create_mnemonic_account_keys(
    wordlist: MnemonicWordlist,
    mode: MnemonicAccountCreationMode,
    passphrase: MnemonicPassphrase,
    derivation_path: DerivationPath,
    search: &VanitySearchControl,
) -> Result<MnemonicAccount, MnemonicAccountKeyCreatorError> {
    #[cfg(any(target_os = "ios", target_os = "macos"))]
    {
        use crate::application::account::{
            DefaultMnemonicAccountKeyCreator, MnemonicAccountKeyCreator,
        };
        DefaultMnemonicAccountKeyCreator::default().create(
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
        Err(MnemonicAccountKeyCreatorError::UnsupportedPlatform)
    }
}
