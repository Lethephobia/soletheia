use crate::application::account::AccountAddress;
use crate::application::keypair::PrivateKeyExporterError;

pub fn export_private_key(address: AccountAddress) -> Result<String, PrivateKeyExporterError> {
    #[cfg(any(target_os = "ios", target_os = "macos"))]
    {
        use crate::application::keypair::PrivateKeyExporter;
        use crate::infrastructure::keychain::storage::KeychainKeypairStore;
        use crate::infrastructure::solana::keypair::SolanaPrivateKeyExporter;

        let keypair = SolanaPrivateKeyExporter(KeychainKeypairStore).export(address)?;
        Ok(keypair.into_string())
    }
    #[cfg(not(any(target_os = "ios", target_os = "macos")))]
    {
        let _ = address;
        Err(PrivateKeyExporterError::UnsupportedPlatform)
    }
}
