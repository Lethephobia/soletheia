use super::{Mnemonic, MnemonicExporter};
use crate::application::storage::{MnemonicId, MnemonicStore, SecretExportError};

pub struct DefaultMnemonicExporter<S>(pub S);

impl<S: MnemonicStore> MnemonicExporter for DefaultMnemonicExporter<S> {
    fn export(&self, id: MnemonicId) -> Result<Mnemonic, SecretExportError> {
        self.0.load(id)
    }
}
