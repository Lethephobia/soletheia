use super::{
    MnemonicWalletAccount, MnemonicWalletAccountCreationMode, MnemonicWalletAccountKeyWriter,
};
use super::{MnemonicWalletAccountKeyCreator, MnemonicWalletAccountKeyCreatorError};
use crate::application::{
    keypair::{DerivationPath, KeypairDeriver, WalletAccountKeypair},
    mnemonic::{
        Mnemonic, MnemonicEntropy, MnemonicEntropyGenerator, MnemonicGenerator, MnemonicPassphrase,
        MnemonicWordlist,
    },
    storage::{KeypairStore, MnemonicStore},
    vanity::VanitySearchControl,
};

pub struct DefaultMnemonicWalletAccountKeyCreator<E, G, D, M, K> {
    entropy_generator: E,
    mnemonic_generator: G,
    deriver: D,
    writer: MnemonicWalletAccountKeyWriter<M, K>,
}

impl<E, G, D, M, K> DefaultMnemonicWalletAccountKeyCreator<E, G, D, M, K> {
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
            writer: MnemonicWalletAccountKeyWriter::new(mnemonic_store, keypair_store),
        }
    }
}

impl<E, G, D, M, K> MnemonicWalletAccountKeyCreator
    for DefaultMnemonicWalletAccountKeyCreator<E, G, D, M, K>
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
        mode: MnemonicWalletAccountCreationMode,
        passphrase: &MnemonicPassphrase,
        derivation_path: &DerivationPath,
        search: &VanitySearchControl,
    ) -> Result<MnemonicWalletAccount, MnemonicWalletAccountKeyCreatorError> {
        let derive = |entropy: MnemonicEntropy| -> Result<
            (Mnemonic, WalletAccountKeypair),
            MnemonicWalletAccountKeyCreatorError,
        > {
            let mnemonic = self.mnemonic_generator.generate(wordlist, &entropy)?;
            let keypair = self
                .deriver
                .derive(&mnemonic, passphrase, derivation_path)?;
            Ok((mnemonic, keypair))
        };
        let (mnemonic, keypair) = match mode {
            MnemonicWalletAccountCreationMode::Entropy(entropy) => derive(entropy)?,
            MnemonicWalletAccountCreationMode::Random(word_count) => {
                derive(self.entropy_generator.generate(word_count)?)?
            }
            MnemonicWalletAccountCreationMode::Vanity {
                word_count,
                pattern,
            } => loop {
                if search.is_stopped() {
                    return Err(MnemonicWalletAccountKeyCreatorError::VanitySearchCancelled);
                }
                let (mnemonic, keypair) = derive(self.entropy_generator.generate(word_count)?)?;
                if search.is_stopped() {
                    return Err(MnemonicWalletAccountKeyCreatorError::VanitySearchCancelled);
                }
                let matched = pattern.matches(keypair.address());
                search.record_attempt();
                if matched {
                    if !search.finish() {
                        return Err(MnemonicWalletAccountKeyCreatorError::VanitySearchCancelled);
                    }
                    break (mnemonic, keypair);
                }
            },
        };
        Ok(self.writer.save(&mnemonic, &keypair)?)
    }
}
