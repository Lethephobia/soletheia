use crate::application::mnemonic::MnemonicExporterError;
use crate::application::storage::MnemonicId;

pub fn export_mnemonic(id: MnemonicId) -> Result<Vec<String>, MnemonicExporterError> {
    #[cfg(any(target_os = "ios", target_os = "macos"))]
    {
        use crate::application::mnemonic::DefaultMnemonicExporter;
        use crate::application::mnemonic::MnemonicExporter;
        use crate::infrastructure::keychain::storage::KeychainMnemonicStore;

        let mnemonic = DefaultMnemonicExporter(KeychainMnemonicStore).export(id)?;
        Ok(mnemonic
            .words()
            .iter()
            .map(|word| word.value().to_owned())
            .collect())
    }
    #[cfg(not(any(target_os = "ios", target_os = "macos")))]
    {
        let _ = id;
        Err(MnemonicExporterError::UnsupportedPlatform)
    }
}
