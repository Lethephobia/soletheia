use super::Base58Keypair;
use crate::application::{account::AccountAddress, storage::SecretExportError};

pub trait PrivateKeyExporter {
    fn export(&self, address: AccountAddress) -> Result<Base58Keypair, SecretExportError>;
}
