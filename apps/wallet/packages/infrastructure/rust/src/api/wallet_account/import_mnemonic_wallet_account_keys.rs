use crate::application::{
    keypair::DerivationPath,
    mnemonic::MnemonicPassphrase,
    wallet_account::{MnemonicWalletAccount, MnemonicWalletAccountKeyImporterError},
};
use zeroize::Zeroizing;

pub fn import_mnemonic_wallet_account_keys(
    phrase: String,
    passphrase: MnemonicPassphrase,
    derivation_path: DerivationPath,
) -> Result<MnemonicWalletAccount, MnemonicWalletAccountKeyImporterError> {
    let phrase = Zeroizing::new(phrase);
    #[cfg(any(target_os = "ios", target_os = "macos"))]
    {
        use crate::application::wallet_account::{
            DefaultMnemonicWalletAccountKeyImporter, MnemonicWalletAccountKeyImporter,
        };
        DefaultMnemonicWalletAccountKeyImporter::default().import(
            &phrase,
            &passphrase,
            &derivation_path,
        )
    }

    #[cfg(not(any(target_os = "ios", target_os = "macos")))]
    {
        let _ = (phrase, passphrase, derivation_path);
        Err(MnemonicWalletAccountKeyImporterError::UnsupportedPlatform)
    }
}
