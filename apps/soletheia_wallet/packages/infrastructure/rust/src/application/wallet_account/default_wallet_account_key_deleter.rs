use super::{WalletAccountKeyDeleter, WalletAccountKeyDeleterError};
use crate::application::account::AccountAddress;
use crate::application::storage::{KeypairStore, MnemonicId, MnemonicStore};

pub struct DefaultWalletAccountKeyDeleter<M, K> {
    mnemonic_store: M,
    keypair_store: K,
}

impl<M, K> DefaultWalletAccountKeyDeleter<M, K> {
    pub fn new(mnemonic_store: M, keypair_store: K) -> Self {
        Self {
            mnemonic_store,
            keypair_store,
        }
    }
}

impl<M: MnemonicStore, K: KeypairStore> WalletAccountKeyDeleter
    for DefaultWalletAccountKeyDeleter<M, K>
{
    fn delete(
        &self,
        address: AccountAddress,
        unused_mnemonic: Option<MnemonicId>,
    ) -> Result<(), WalletAccountKeyDeleterError> {
        self.keypair_store
            .delete(address)
            .map_err(WalletAccountKeyDeleterError::KeypairStorage)?;
        if let Some(id) = unused_mnemonic {
            self.mnemonic_store
                .delete(id)
                .map_err(WalletAccountKeyDeleterError::MnemonicStorage)?;
        }
        Ok(())
    }
}
