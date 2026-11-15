use super::Mnemonic;
use super::MnemonicExporterError;
use crate::application::storage::MnemonicId;

pub trait MnemonicExporter {
    fn export(&self, id: MnemonicId) -> Result<Mnemonic, MnemonicExporterError>;
}
