use super::MnemonicExporterError;
use super::{Mnemonic, MnemonicExporter};
use crate::application::storage::{MnemonicId, MnemonicStore};

pub struct DefaultMnemonicExporter<S>(pub S);

impl<S: MnemonicStore> MnemonicExporter for DefaultMnemonicExporter<S> {
    fn export(&self, id: MnemonicId) -> Result<Mnemonic, MnemonicExporterError> {
        self.0.load(id).map_err(Into::into)
    }
}
