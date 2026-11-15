use super::Base58Keypair;
use super::PrivateKeyExporterError;
use crate::application::account::AccountAddress;

pub trait PrivateKeyExporter {
    fn export(&self, address: AccountAddress) -> Result<Base58Keypair, PrivateKeyExporterError>;
}
