use super::{KeypairStoreError, KeypairStoreLoadError};
use crate::application::account::AccountAddress;
use crate::application::keypair::WalletAccountKeypair;

pub trait KeypairStore {
    fn load(&self, address: AccountAddress) -> Result<WalletAccountKeypair, KeypairStoreLoadError>;

    /// Inserts by public address. A failed insert must leave existing entries intact.
    fn save(&self, keypair: &WalletAccountKeypair) -> Result<(), KeypairStoreError>;

    /// Succeeds if the keypair is already absent.
    fn delete(&self, address: AccountAddress) -> Result<(), KeypairStoreError>;
}
