use super::{MnemonicAccount, MnemonicAccountKeyWriter};
use super::{MnemonicAccountKeyCreator, MnemonicAccountKeyCreatorError};
use crate::application::{
    keypair::{DerivationPath, KeypairDeriver},
    mnemonic::{
        MnemonicEntropyGenerator, MnemonicGenerationSource, MnemonicGenerator, MnemonicPassphrase,
        MnemonicWordlist,
    },
    storage::{KeypairStore, MnemonicStore},
};

pub struct DefaultMnemonicAccountKeyCreator<E, G, D, M, K> {
    entropy_generator: E,
    mnemonic_generator: G,
    deriver: D,
    writer: MnemonicAccountKeyWriter<M, K>,
}

impl<E, G, D, M, K> DefaultMnemonicAccountKeyCreator<E, G, D, M, K> {
    pub fn new(
        entropy_generator: E,
        mnemonic_generator: G,
        deriver: D,
        mnemonic_store: M,
        keypair_store: K,
    ) -> Self {
        Self {
            entropy_generator,
            mnemonic_generator,
            deriver,
            writer: MnemonicAccountKeyWriter::new(mnemonic_store, keypair_store),
        }
    }
}

impl<E, G, D, M, K> MnemonicAccountKeyCreator for DefaultMnemonicAccountKeyCreator<E, G, D, M, K>
where
    E: MnemonicEntropyGenerator,
    G: MnemonicGenerator,
    D: KeypairDeriver,
    M: MnemonicStore,
    K: KeypairStore,
{
    fn create(
        &self,
        wordlist: MnemonicWordlist,
        source: MnemonicGenerationSource,
        passphrase: &MnemonicPassphrase,
        derivation_path: &DerivationPath,
    ) -> Result<MnemonicAccount, MnemonicAccountKeyCreatorError> {
        let mnemonic = {
            let entropy = match source {
                MnemonicGenerationSource::Random(count) => {
                    self.entropy_generator.generate(count)?
                }
                MnemonicGenerationSource::Entropy(entropy) => entropy,
            };
            self.mnemonic_generator.generate(wordlist, &entropy)?
        };
        let keypair = self
            .deriver
            .derive(&mnemonic, passphrase, derivation_path)?;
        Ok(self.writer.save(&mnemonic, &keypair)?)
    }
}
