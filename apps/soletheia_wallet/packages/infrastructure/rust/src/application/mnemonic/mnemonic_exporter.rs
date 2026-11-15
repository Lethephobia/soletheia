use super::Mnemonic;
use crate::application::storage::{MnemonicId, SecretExportError};

pub trait MnemonicExporter {
    fn export(&self, id: MnemonicId) -> Result<Mnemonic, SecretExportError>;
}
