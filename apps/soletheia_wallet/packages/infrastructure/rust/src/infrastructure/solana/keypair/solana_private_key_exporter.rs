use crate::application::keypair::PrivateKeyExporterError;
use crate::application::{
    account::AccountAddress,
    keypair::{Base58Keypair, PrivateKeyExporter},
    storage::KeypairStore,
};
use solana_keypair::Keypair;

pub struct SolanaPrivateKeyExporter<S>(pub S);

impl<S: KeypairStore> PrivateKeyExporter for SolanaPrivateKeyExporter<S> {
    fn export(&self, address: AccountAddress) -> Result<Base58Keypair, PrivateKeyExporterError> {
        let keypair = self.0.load(address)?;
        let keypair = Keypair::new_from_array(*keypair.private_key().value());
        Ok(Base58Keypair::from_encoded(keypair.to_base58_string()))
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::application::keypair::{KeypairParser, PrivateKey, WalletAccountKeypair};
    use crate::application::storage::{KeypairStoreError, KeypairStoreLoadError};
    use crate::infrastructure::solana::keypair::SolanaKeypairParser;
    use solana_keypair::Signer;

    struct SavedKey(Keypair);

    impl KeypairStore for SavedKey {
        fn load(
            &self,
            address: AccountAddress,
        ) -> Result<WalletAccountKeypair, KeypairStoreLoadError> {
            if *address.value() != self.0.pubkey().to_bytes() {
                return Err(KeypairStoreLoadError::NotFound);
            }
            Ok(WalletAccountKeypair::new(
                address,
                PrivateKey::new(*self.0.secret_bytes()),
            ))
        }

        fn save(&self, _: &WalletAccountKeypair) -> Result<(), KeypairStoreError> {
            unreachable!()
        }

        fn delete(&self, _: AccountAddress) -> Result<(), KeypairStoreError> {
            unreachable!()
        }
    }

    #[test]
    fn exports_a_base58_keypair_accepted_by_private_key_import() {
        let key = Keypair::new();
        let address = AccountAddress::new(key.pubkey().to_bytes());
        let secret = PrivateKey::new(*key.secret_bytes());
        let exporter = SolanaPrivateKeyExporter(SavedKey(key));
        let encoded = exporter.export(address).unwrap();
        let imported = SolanaKeypairParser.parse(&encoded.into_string()).unwrap();
        assert_eq!(imported.address(), address);
        assert!(imported.private_key().value() == secret.value());
    }
}
