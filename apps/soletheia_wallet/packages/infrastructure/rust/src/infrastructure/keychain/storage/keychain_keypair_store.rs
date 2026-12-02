use super::keychain_item::KeychainItem;
use crate::application::storage::KeypairStoreLoadError;
use crate::application::{
    account::AccountAddress,
    keypair::{PrivateKey, WalletAccountKeypair},
    storage::{KeypairStore, KeypairStoreError},
};
use solana_keypair::Address;
use zeroize::Zeroizing;

pub struct KeychainKeypairStore;

impl KeychainKeypairStore {
    const SERVICE: &str = "soletheia.wallet.account-secret";
    const VERSION: u8 = 3;

    fn decode_keypair(
        data: &[u8],
        address: AccountAddress,
    ) -> Result<WalletAccountKeypair, KeypairStoreLoadError> {
        use solana_keypair::{Keypair, Signer};
        let Some((&Self::VERSION, secret)) = data.split_first() else {
            return Err(KeypairStoreLoadError::InvalidRecord);
        };
        let bytes = secret
            .try_into()
            .map_err(|_| KeypairStoreLoadError::InvalidRecord)?;
        let keypair = Keypair::new_from_array(bytes);
        if keypair.pubkey().to_bytes() != *address.value() {
            return Err(KeypairStoreLoadError::InvalidRecord);
        }
        Ok(WalletAccountKeypair::new(address, PrivateKey::new(bytes)))
    }

    // v3: user-presence-protected record, version followed by the 32 signing bytes.
    fn encode_keypair(keypair: &WalletAccountKeypair) -> Zeroizing<Vec<u8>> {
        let mut data = Zeroizing::new(Vec::with_capacity(1 + keypair.private_key().value().len()));
        data.push(Self::VERSION);
        data.extend_from_slice(keypair.private_key().value());
        data
    }

    fn map_load_error(error: security_framework::base::Error) -> KeypairStoreLoadError {
        match error.code() {
            -128 => KeypairStoreLoadError::Canceled, // errSecUserCanceled
            security_framework_sys::base::errSecItemNotFound => KeypairStoreLoadError::NotFound,
            status => KeypairStoreLoadError::Keychain(status),
        }
    }

    fn map_insert_error(error: security_framework::base::Error) -> KeypairStoreError {
        match error.code() {
            security_framework_sys::base::errSecDuplicateItem => KeypairStoreError::AlreadyExists,
            status => KeypairStoreError::Keychain(status),
        }
    }
}

impl KeypairStore for KeychainKeypairStore {
    fn load(&self, address: AccountAddress) -> Result<WalletAccountKeypair, KeypairStoreLoadError> {
        let account = Address::new_from_array(*address.value()).to_string();
        let record = KeychainItem::load(Self::SERVICE, &account).map_err(Self::map_load_error)?;
        Self::decode_keypair(&record, address)
    }

    fn delete(&self, address: AccountAddress) -> Result<(), KeypairStoreError> {
        let account = Address::new_from_array(*address.value()).to_string();
        KeychainItem::delete(Self::SERVICE, &account).map_err(KeypairStoreError::Keychain)
    }

    fn save(&self, keypair: &WalletAccountKeypair) -> Result<(), KeypairStoreError> {
        let account = Address::new_from_array(*keypair.address().value()).to_string();
        KeychainItem::insert(Self::SERVICE, &account, &Self::encode_keypair(keypair))
            .map_err(Self::map_insert_error)
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use solana_keypair::{Keypair, Signer};

    impl WalletAccountKeypair {
        fn test_keypair() -> WalletAccountKeypair {
            let key = Keypair::new();
            WalletAccountKeypair::new(
                AccountAddress::new(key.pubkey().to_bytes()),
                PrivateKey::new(*key.secret_bytes()),
            )
        }
    }

    #[test]
    fn stores_only_the_version_and_signing_bytes() {
        let key = WalletAccountKeypair::test_keypair();
        let record = KeychainKeypairStore::encode_keypair(&key);

        assert_eq!(record[0], KeychainKeypairStore::VERSION);
        assert!(&record[1..] == key.private_key().value());
    }

    #[test]
    fn decodes_only_protected_records_for_the_requested_address() {
        let key = WalletAccountKeypair::test_keypair();
        let mut record = KeychainKeypairStore::encode_keypair(&key);
        let decoded = KeychainKeypairStore::decode_keypair(&record, key.address()).unwrap();
        assert!(decoded.private_key().value() == key.private_key().value());
        assert!(KeychainKeypairStore::decode_keypair(
            &record,
            WalletAccountKeypair::test_keypair().address()
        )
        .is_err());
        record[0] = 2;
        assert!(KeychainKeypairStore::decode_keypair(&record, key.address()).is_err());
    }

    #[test]
    #[ignore = "requires a signed test process with Keychain access"]
    fn keychain_preserves_original_key_on_duplicate() {
        use security_framework::passwords::{
            delete_generic_password_options, generic_password, PasswordOptions,
        };

        let key = WalletAccountKeypair::test_keypair();
        let account = Address::new_from_array(*key.address().value()).to_string();
        let options = || {
            let mut options =
                PasswordOptions::new_generic_password(KeychainKeypairStore::SERVICE, &account);
            options.use_protected_keychain();
            options
        };
        KeychainKeypairStore.save(&key).unwrap();
        let duplicate = KeychainKeypairStore.save(&key);
        let stored = generic_password(options()).map(Zeroizing::new);
        delete_generic_password_options(options()).unwrap();

        assert_eq!(duplicate, Err(KeypairStoreError::AlreadyExists));
        assert!(
            stored.unwrap().as_slice() == KeychainKeypairStore::encode_keypair(&key).as_slice()
        );
    }
}
