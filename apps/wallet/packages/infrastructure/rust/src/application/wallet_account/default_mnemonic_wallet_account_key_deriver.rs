use super::{MnemonicWalletAccountKeyDeriver, MnemonicWalletAccountKeyDeriverError};
use crate::application::account::AccountAddress;
use crate::application::{
    keypair::{DerivationPath, KeypairDeriver},
    mnemonic::MnemonicPassphrase,
    storage::{KeypairStore, MnemonicId, MnemonicStore},
};

pub struct DefaultMnemonicWalletAccountKeyDeriver<D, M, K> {
    deriver: D,
    mnemonic_store: M,
    keypair_store: K,
}

impl<D, M, K> DefaultMnemonicWalletAccountKeyDeriver<D, M, K> {
    pub fn new(deriver: D, mnemonic_store: M, keypair_store: K) -> Self {
        Self {
            deriver,
            mnemonic_store,
            keypair_store,
        }
    }
}

impl<D: KeypairDeriver, M: MnemonicStore, K: KeypairStore> MnemonicWalletAccountKeyDeriver
    for DefaultMnemonicWalletAccountKeyDeriver<D, M, K>
{
    fn derive(
        &self,
        mnemonic_id: MnemonicId,
        passphrase: &MnemonicPassphrase,
        existing_address: AccountAddress,
        existing_path: &DerivationPath,
        new_path: &DerivationPath,
    ) -> Result<AccountAddress, MnemonicWalletAccountKeyDeriverError> {
        let mnemonic = self.mnemonic_store.load(mnemonic_id)?;
        if self
            .deriver
            .derive(&mnemonic, passphrase, existing_path)?
            .address()
            != existing_address
        {
            return Err(MnemonicWalletAccountKeyDeriverError::AddressMismatch);
        }

        let keypair = self.deriver.derive(&mnemonic, passphrase, new_path)?;
        self.keypair_store.save(&keypair)?;
        Ok(keypair.address())
    }
}
