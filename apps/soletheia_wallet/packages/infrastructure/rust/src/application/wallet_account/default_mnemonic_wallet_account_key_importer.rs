use super::{MnemonicWalletAccount, MnemonicWalletAccountKeyWriter};
use super::{MnemonicWalletAccountKeyImporter, MnemonicWalletAccountKeyImporterError};
use crate::application::{
    keypair::{DerivationPath, KeypairDeriver},
    mnemonic::{MnemonicParser, MnemonicPassphrase},
    storage::{KeypairStore, MnemonicStore},
};

pub struct DefaultMnemonicWalletAccountKeyImporter<P, D, M, K> {
    parser: P,
    deriver: D,
    writer: MnemonicWalletAccountKeyWriter<M, K>,
}

impl<P, D, M, K> DefaultMnemonicWalletAccountKeyImporter<P, D, M, K> {
    pub fn new(parser: P, deriver: D, mnemonic_store: M, keypair_store: K) -> Self {
        Self {
            parser,
            deriver,
            writer: MnemonicWalletAccountKeyWriter::new(mnemonic_store, keypair_store),
        }
    }
}

impl<P: MnemonicParser, D: KeypairDeriver, M: MnemonicStore, K: KeypairStore>
    MnemonicWalletAccountKeyImporter for DefaultMnemonicWalletAccountKeyImporter<P, D, M, K>
{
    fn import(
        &self,
        phrase: &str,
        passphrase: &MnemonicPassphrase,
        derivation_path: &DerivationPath,
    ) -> Result<MnemonicWalletAccount, MnemonicWalletAccountKeyImporterError> {
        let mnemonic = self.parser.parse(phrase)?;
        let keypair = self
            .deriver
            .derive(&mnemonic, passphrase, derivation_path)?;
        Ok(self.writer.save(&mnemonic, &keypair)?)
    }
}
