use super::{KeypairStoreError, SecretExportError};
use crate::application::account::AccountAddress;
use crate::application::keypair::AccountKeypair;

pub trait KeypairStore {
    fn load(&self, address: AccountAddress) -> Result<AccountKeypair, SecretExportError>;

    /// Inserts by public address. A failed insert must leave existing entries intact.
    fn save(&self, keypair: &AccountKeypair) -> Result<(), KeypairStoreError>;

    /// Succeeds if the keypair is already absent.
    fn delete(&self, address: AccountAddress) -> Result<(), KeypairStoreError>;
}
