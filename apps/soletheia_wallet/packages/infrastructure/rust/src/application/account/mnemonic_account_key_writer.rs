use super::{MnemonicAccount, MnemonicAccountKeyWriterError};
use crate::application::{
    keypair::AccountKeypair,
    mnemonic::Mnemonic,
    storage::{KeypairStore, MnemonicStore},
};

pub(super) struct MnemonicAccountKeyWriter<M, K> {
    mnemonic_store: M,
    keypair_store: K,
}

impl<M, K> MnemonicAccountKeyWriter<M, K> {
    pub(super) fn new(mnemonic_store: M, keypair_store: K) -> Self {
        Self {
            mnemonic_store,
            keypair_store,
        }
    }
}

impl<M: MnemonicStore, K: KeypairStore> MnemonicAccountKeyWriter<M, K> {
    pub(super) fn save(
        &self,
        mnemonic: &Mnemonic,
        keypair: &AccountKeypair,
    ) -> Result<MnemonicAccount, MnemonicAccountKeyWriterError> {
        let id = self
            .mnemonic_store
            .save(mnemonic)
            .map_err(MnemonicAccountKeyWriterError::MnemonicStorage)?;

        if let Err(save) = self.keypair_store.save(keypair) {
            if let Err(cleanup) = self.mnemonic_store.delete(id) {
                return Err(MnemonicAccountKeyWriterError::MnemonicCleanup { id, save, cleanup });
            }
            return Err(MnemonicAccountKeyWriterError::KeypairStorage(save));
        }

        Ok(MnemonicAccount {
            address: keypair.address(),
            mnemonic_id: id,
        })
    }
}
