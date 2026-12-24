use crate::application::{
    account::AccountAddress,
    keypair::KeypairParser,
    storage::KeypairStore,
    wallet_account::{PrivateKeyWalletAccountKeyImporter, PrivateKeyWalletAccountKeyImporterError},
};

pub struct DefaultPrivateKeyWalletAccountKeyImporter<P, S> {
    keypair_parser: P,
    keypair_store: S,
}

impl<P, S> DefaultPrivateKeyWalletAccountKeyImporter<P, S> {
    pub fn new(keypair_parser: P, keypair_store: S) -> Self {
        Self {
            keypair_parser,
            keypair_store,
        }
    }
}

impl<P: KeypairParser, S: KeypairStore> PrivateKeyWalletAccountKeyImporter
    for DefaultPrivateKeyWalletAccountKeyImporter<P, S>
{
    fn import(
        &self,
        private_key: &str,
    ) -> Result<AccountAddress, PrivateKeyWalletAccountKeyImporterError> {
        let keypair = self
            .keypair_parser
            .parse(private_key)
            .map_err(|_| PrivateKeyWalletAccountKeyImporterError::InvalidPrivateKey)?;
        self.keypair_store.save(&keypair)?;
        Ok(keypair.address())
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::application::storage::{KeypairStoreError, KeypairStoreLoadError};
    use crate::{
        application::keypair::WalletAccountKeypair,
        infrastructure::solana::keypair::SolanaKeypairParser,
    };
    use solana_keypair::{Keypair, Signer};
    use std::cell::Cell;

    #[derive(Default)]
    struct Store {
        address: Cell<Option<AccountAddress>>,
    }

    impl KeypairStore for Store {
        fn load(&self, _: AccountAddress) -> Result<WalletAccountKeypair, KeypairStoreLoadError> {
            panic!("unexpected load")
        }

        fn save(&self, keypair: &WalletAccountKeypair) -> Result<(), KeypairStoreError> {
            if self.address.get().is_some() {
                return Err(KeypairStoreError::AlreadyExists);
            }
            assert_eq!(
                Keypair::new_from_array(*keypair.private_key().value())
                    .pubkey()
                    .to_bytes(),
                *keypair.address().value()
            );
            self.address.set(Some(keypair.address()));
            Ok(())
        }

        fn delete(&self, _: AccountAddress) -> Result<(), KeypairStoreError> {
            unreachable!()
        }
    }

    #[test]
    fn imports_base58_and_cli_keypairs_without_overwriting_existing_keys() {
        let key = Keypair::new();
        let address = AccountAddress::new(key.pubkey().to_bytes());
        for input in [key.to_base58_string(), format!("{:?}", key.to_bytes())] {
            let importer = DefaultPrivateKeyWalletAccountKeyImporter::new(
                SolanaKeypairParser,
                Store::default(),
            );
            assert_eq!(importer.import(&input), Ok(address));
            assert_eq!(importer.keypair_store.address.get(), Some(address));
            assert_eq!(
                importer.import(&input),
                Err(KeypairStoreError::AlreadyExists.into())
            );
        }
    }

    #[test]
    fn rejects_public_addresses_and_inconsistent_keypairs_before_saving() {
        let importer =
            DefaultPrivateKeyWalletAccountKeyImporter::new(SolanaKeypairParser, Store::default());
        let key = Keypair::new();
        let mut bytes = key.to_bytes();
        bytes[63] ^= 1;
        for input in [
            key.pubkey().to_string(),
            format!("{bytes:?}"),
            "[256]".into(),
            String::new(),
        ] {
            assert_eq!(
                importer.import(&input),
                Err(PrivateKeyWalletAccountKeyImporterError::InvalidPrivateKey)
            );
        }
        assert!(importer.keypair_store.address.get().is_none());
    }
}
