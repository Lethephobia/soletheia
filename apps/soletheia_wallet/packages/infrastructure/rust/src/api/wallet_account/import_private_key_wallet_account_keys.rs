use crate::application::{
    account::AccountAddress, wallet_account::PrivateKeyWalletAccountKeyImporterError,
};
use zeroize::Zeroizing;

pub fn import_private_key_wallet_account_keys(
    private_key: String,
) -> Result<AccountAddress, PrivateKeyWalletAccountKeyImporterError> {
    let private_key = Zeroizing::new(private_key);
    #[cfg(any(target_os = "ios", target_os = "macos"))]
    {
        use crate::{
            application::wallet_account::{
                DefaultPrivateKeyWalletAccountKeyImporter, PrivateKeyWalletAccountKeyImporter,
            },
            infrastructure::{
                keychain::storage::KeychainKeypairStore, solana::keypair::SolanaKeypairParser,
            },
        };
        DefaultPrivateKeyWalletAccountKeyImporter::new(SolanaKeypairParser, KeychainKeypairStore)
            .import(&private_key)
    }
    #[cfg(not(any(target_os = "ios", target_os = "macos")))]
    {
        let _ = private_key;
        Err(PrivateKeyWalletAccountKeyImporterError::UnsupportedPlatform)
    }
}
