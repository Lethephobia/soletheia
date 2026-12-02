use super::PrivateKeyWalletAccountKeyImporterError;
use crate::application::account::AccountAddress;

pub trait PrivateKeyWalletAccountKeyImporter {
    fn import(
        &self,
        private_key: &str,
    ) -> Result<AccountAddress, PrivateKeyWalletAccountKeyImporterError>;
}
