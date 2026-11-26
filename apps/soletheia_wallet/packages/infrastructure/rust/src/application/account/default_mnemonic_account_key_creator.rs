use super::{MnemonicAccount, MnemonicAccountCreationMode, MnemonicAccountKeyWriter};
use super::{MnemonicAccountKeyCreator, MnemonicAccountKeyCreatorError};
use crate::application::{
    keypair::{AccountKeypair, DerivationPath, KeypairDeriver},
    mnemonic::{
        Mnemonic, MnemonicEntropy, MnemonicEntropyGenerator, MnemonicGenerator, MnemonicPassphrase,
        MnemonicWordlist,
    },
    storage::{KeypairStore, MnemonicStore},
    vanity::VanitySearchControl,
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
        mode: MnemonicAccountCreationMode,
        passphrase: &MnemonicPassphrase,
        derivation_path: &DerivationPath,
        search: &VanitySearchControl,
    ) -> Result<MnemonicAccount, MnemonicAccountKeyCreatorError> {
        let derive = |entropy: MnemonicEntropy| -> Result<(Mnemonic, AccountKeypair), MnemonicAccountKeyCreatorError> {
            let mnemonic = self.mnemonic_generator.generate(wordlist, &entropy)?;
            let keypair = self.deriver.derive(&mnemonic, passphrase, derivation_path)?;
            Ok((mnemonic, keypair))
        };
        let (mnemonic, keypair) = match mode {
            MnemonicAccountCreationMode::Entropy(entropy) => derive(entropy)?,
            MnemonicAccountCreationMode::Random(word_count) => {
                derive(self.entropy_generator.generate(word_count)?)?
            }
            MnemonicAccountCreationMode::Vanity {
                word_count,
                pattern,
            } => loop {
                if search.is_stopped() {
                    return Err(MnemonicAccountKeyCreatorError::VanitySearchCancelled);
                }
                let (mnemonic, keypair) = derive(self.entropy_generator.generate(word_count)?)?;
                if search.is_stopped() {
                    return Err(MnemonicAccountKeyCreatorError::VanitySearchCancelled);
                }
                let matched = pattern.matches(keypair.address());
                search.record_attempt();
                if matched {
                    if !search.finish() {
                        return Err(MnemonicAccountKeyCreatorError::VanitySearchCancelled);
                    }
                    break (mnemonic, keypair);
                }
            },
        };
        Ok(self.writer.save(&mnemonic, &keypair)?)
    }
}
