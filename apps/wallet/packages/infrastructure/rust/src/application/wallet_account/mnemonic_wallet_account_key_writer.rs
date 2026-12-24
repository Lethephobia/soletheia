use super::{MnemonicWalletAccount, MnemonicWalletAccountKeyWriterError};
use crate::application::{
    keypair::WalletAccountKeypair,
    mnemonic::Mnemonic,
    storage::{KeypairStore, MnemonicStore},
};

pub(super) struct MnemonicWalletAccountKeyWriter<M, K> {
    mnemonic_store: M,
    keypair_store: K,
}

impl<M, K> MnemonicWalletAccountKeyWriter<M, K> {
    pub(super) fn new(mnemonic_store: M, keypair_store: K) -> Self {
        Self {
            mnemonic_store,
            keypair_store,
        }
    }
}

impl<M: MnemonicStore, K: KeypairStore> MnemonicWalletAccountKeyWriter<M, K> {
    pub(super) fn save(
        &self,
        mnemonic: &Mnemonic,
        keypair: &WalletAccountKeypair,
    ) -> Result<MnemonicWalletAccount, MnemonicWalletAccountKeyWriterError> {
        let id = self
            .mnemonic_store
            .save(mnemonic)
            .map_err(MnemonicWalletAccountKeyWriterError::MnemonicStorage)?;

        if let Err(save) = self.keypair_store.save(keypair) {
            if let Err(cleanup) = self.mnemonic_store.delete(id) {
                return Err(MnemonicWalletAccountKeyWriterError::MnemonicCleanup {
                    id,
                    save,
                    cleanup,
                });
            }
            return Err(MnemonicWalletAccountKeyWriterError::KeypairStorage(save));
        }

        Ok(MnemonicWalletAccount {
            address: keypair.address(),
            mnemonic_id: id,
        })
    }
}
