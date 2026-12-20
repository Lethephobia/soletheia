pub mod bip39;
pub mod getrandom;
#[cfg(any(target_os = "macos", target_os = "ios"))]
pub mod keychain;
pub mod serde_json;
pub mod solana;

#[cfg(any(target_os = "ios", target_os = "macos"))]
use crate::{
    application::wallet_account::{
        DefaultMnemonicWalletAccountKeyCreator, DefaultMnemonicWalletAccountKeyDeriver,
        DefaultMnemonicWalletAccountKeyImporter, DefaultWalletAccountKeyDeleter,
    },
    infrastructure::{
        bip39::mnemonic::{Bip39MnemonicGenerator, Bip39MnemonicParser},
        getrandom::mnemonic::GetrandomMnemonicEntropyGenerator,
        keychain::storage::{KeychainKeypairStore, KeychainMnemonicStore},
        solana::keypair::SolanaKeypairDeriver,
    },
};

#[cfg(any(target_os = "ios", target_os = "macos"))]
impl Default
    for DefaultMnemonicWalletAccountKeyCreator<
        GetrandomMnemonicEntropyGenerator,
        Bip39MnemonicGenerator,
        SolanaKeypairDeriver,
        KeychainMnemonicStore,
        KeychainKeypairStore,
    >
{
    fn default() -> Self {
        Self::new(
            GetrandomMnemonicEntropyGenerator,
            Bip39MnemonicGenerator,
            SolanaKeypairDeriver,
            KeychainMnemonicStore,
            KeychainKeypairStore,
        )
    }
}

#[cfg(any(target_os = "ios", target_os = "macos"))]
impl Default
    for DefaultMnemonicWalletAccountKeyDeriver<
        SolanaKeypairDeriver,
        KeychainMnemonicStore,
        KeychainKeypairStore,
    >
{
    fn default() -> Self {
        Self::new(
            SolanaKeypairDeriver,
            KeychainMnemonicStore,
            KeychainKeypairStore,
        )
    }
}

#[cfg(any(target_os = "ios", target_os = "macos"))]
impl Default
    for DefaultMnemonicWalletAccountKeyImporter<
        Bip39MnemonicParser,
        SolanaKeypairDeriver,
        KeychainMnemonicStore,
        KeychainKeypairStore,
    >
{
    fn default() -> Self {
        Self::new(
            Bip39MnemonicParser,
            SolanaKeypairDeriver,
            KeychainMnemonicStore,
            KeychainKeypairStore,
        )
    }
}

#[cfg(any(target_os = "ios", target_os = "macos"))]
impl Default for DefaultWalletAccountKeyDeleter<KeychainMnemonicStore, KeychainKeypairStore> {
    fn default() -> Self {
        Self::new(KeychainMnemonicStore, KeychainKeypairStore)
    }
}

#[cfg(test)]
mod tests {
    use crate::application::keypair::KeypairDeriverError;
    use crate::application::vanity::VanitySearchControl;
    use crate::application::{
        account::AccountAddress,
        keypair::{DerivationPath, KeypairDeriver, WalletAccountKeypair},
        mnemonic::{
            Mnemonic, MnemonicEntropy, MnemonicEntropyGenerator, MnemonicEntropyGeneratorError,
            MnemonicGenerator, MnemonicPassphrase, MnemonicWordCount, MnemonicWordlist,
        },
        storage::{
            KeypairStore, KeypairStoreError, KeypairStoreLoadError, MnemonicId, MnemonicStore,
            MnemonicStoreError, MnemonicStoreLoadError,
        },
        wallet_account::{
            DefaultMnemonicWalletAccountKeyCreator, DefaultMnemonicWalletAccountKeyDeriver,
            MnemonicWalletAccount, MnemonicWalletAccountCreationMode,
            MnemonicWalletAccountKeyCreator, MnemonicWalletAccountKeyCreatorError,
            MnemonicWalletAccountKeyDeriver, MnemonicWalletAccountKeyDeriverError,
        },
    };
    use crate::infrastructure::{
        bip39::mnemonic::Bip39MnemonicGenerator, solana::keypair::SolanaKeypairDeriver,
    };
    use std::cell::{Cell, RefCell};
    use std::collections::HashSet;

    #[derive(Default)]
    struct TestMnemonics {
        entries: RefCell<HashSet<MnemonicId>>,
        next: Cell<u8>,
        fail_delete: bool,
    }

    impl MnemonicStore for &TestMnemonics {
        fn load(&self, _: MnemonicId) -> Result<Mnemonic, MnemonicStoreLoadError> {
            panic!("unexpected load")
        }

        fn save(&self, mnemonic: &Mnemonic) -> Result<MnemonicId, MnemonicStoreError> {
            assert!(mnemonic.words().last().unwrap().value() == "about");
            let id = MnemonicId {
                value: [self.next.get(); 16],
            };
            self.next.set(self.next.get() + 1);
            if self.entries.borrow_mut().insert(id) {
                Ok(id)
            } else {
                Err(MnemonicStoreError::AlreadyExists)
            }
        }

        fn delete(&self, id: MnemonicId) -> Result<(), MnemonicStoreError> {
            if self.fail_delete {
                return Err(MnemonicStoreError::Keychain(-1));
            }
            assert!(self.entries.borrow_mut().remove(&id));
            Ok(())
        }
    }

    struct TestKeys<F>(F);

    impl<F: Fn(&WalletAccountKeypair) -> Result<(), KeypairStoreError>> KeypairStore for TestKeys<F> {
        fn load(&self, _: AccountAddress) -> Result<WalletAccountKeypair, KeypairStoreLoadError> {
            panic!("unexpected load")
        }

        fn delete(&self, _: AccountAddress) -> Result<(), KeypairStoreError> {
            panic!("unexpected delete")
        }
        fn save(&self, keypair: &WalletAccountKeypair) -> Result<(), KeypairStoreError> {
            (self.0)(keypair)
        }
    }

    struct StoredMnemonic(MnemonicId);

    impl MnemonicStore for StoredMnemonic {
        fn load(&self, id: MnemonicId) -> Result<Mnemonic, MnemonicStoreLoadError> {
            if id != self.0 {
                return Err(MnemonicStoreLoadError::NotFound);
            }
            Ok(Bip39MnemonicGenerator
                .generate(MnemonicWordlist::English, &vec![0; 16].try_into().unwrap())
                .unwrap())
        }

        fn save(&self, _: &Mnemonic) -> Result<MnemonicId, MnemonicStoreError> {
            panic!("unexpected mnemonic save")
        }

        fn delete(&self, _: MnemonicId) -> Result<(), MnemonicStoreError> {
            panic!("unexpected mnemonic delete")
        }
    }

    #[test]
    fn saves_only_new_keys_for_the_verified_mnemonic() {
        let id = MnemonicId::new();
        let store = StoredMnemonic(id);
        let mnemonic = store.load(id).unwrap();
        let passphrase = MnemonicPassphrase::new("TREZOR".into());
        let original = "m/44'/501'/0'/0'".parse().unwrap();
        let next = "m/44'/501'/1'/0'".parse().unwrap();
        let existing = SolanaKeypairDeriver
            .derive(&mnemonic, &passphrase, &original)
            .unwrap();
        let expected = SolanaKeypairDeriver
            .derive(&mnemonic, &passphrase, &next)
            .unwrap();
        assert_ne!(existing.address(), expected.address());

        let saved = Cell::new(false);
        let keys = TestKeys(|key: &WalletAccountKeypair| {
            if key.address() == existing.address() {
                return Err(KeypairStoreError::AlreadyExists);
            }
            assert_eq!(key.address(), expected.address());
            assert!(key.private_key().value() == expected.private_key().value());
            saved.set(true);
            Ok(())
        });
        let service =
            DefaultMnemonicWalletAccountKeyDeriver::new(SolanaKeypairDeriver, store, keys);
        assert!(matches!(
            service.derive(id, &passphrase, existing.address(), &original, &original),
            Err(MnemonicWalletAccountKeyDeriverError::KeypairStorage(
                KeypairStoreError::AlreadyExists
            ))
        ));
        assert!(!saved.get());
        assert_eq!(
            service
                .derive(id, &passphrase, existing.address(), &original, &next)
                .unwrap(),
            expected.address()
        );
        assert!(saved.get());
    }

    #[test]
    fn rejects_an_unverified_wallet_account_before_writing_keys() {
        let id = MnemonicId::new();
        let store = StoredMnemonic(id);
        let original = "m/44'/501'/0'/0'".parse().unwrap();
        let next = "m/44'/501'/1'/0'".parse().unwrap();
        let passphrase = MnemonicPassphrase::new("TREZOR".into());
        let address = SolanaKeypairDeriver
            .derive(&store.load(id).unwrap(), &passphrase, &original)
            .unwrap()
            .address();
        let service = DefaultMnemonicWalletAccountKeyDeriver::new(
            SolanaKeypairDeriver,
            store,
            UnexpectedStorage,
        );
        assert!(matches!(
            service.derive(
                id,
                &MnemonicPassphrase::default(),
                address,
                &original,
                &next
            ),
            Err(MnemonicWalletAccountKeyDeriverError::AddressMismatch)
        ));
        assert!(matches!(
            service.derive(MnemonicId::new(), &passphrase, address, &original, &next),
            Err(MnemonicWalletAccountKeyDeriverError::MnemonicLoad(
                MnemonicStoreLoadError::NotFound
            ))
        ));
    }

    struct CountingDeriver<'a>(&'a Cell<u32>);

    impl KeypairDeriver for CountingDeriver<'_> {
        fn derive(
            &self,
            mnemonic: &Mnemonic,
            passphrase: &MnemonicPassphrase,
            path: &DerivationPath,
        ) -> Result<WalletAccountKeypair, KeypairDeriverError> {
            self.0.set(self.0.get() + 1);
            SolanaKeypairDeriver.derive(mnemonic, passphrase, path)
        }
    }

    struct UnexpectedStorage;

    impl MnemonicStore for UnexpectedStorage {
        fn load(&self, _: MnemonicId) -> Result<Mnemonic, MnemonicStoreLoadError> {
            panic!("unexpected load")
        }

        fn save(&self, _: &Mnemonic) -> Result<MnemonicId, MnemonicStoreError> {
            panic!("unexpected save")
        }
        fn delete(&self, _: MnemonicId) -> Result<(), MnemonicStoreError> {
            panic!("unexpected delete")
        }
    }

    impl KeypairStore for UnexpectedStorage {
        fn load(&self, _: AccountAddress) -> Result<WalletAccountKeypair, KeypairStoreLoadError> {
            panic!("unexpected load")
        }

        fn delete(&self, _: AccountAddress) -> Result<(), KeypairStoreError> {
            panic!("unexpected delete")
        }
        fn save(&self, _: &WalletAccountKeypair) -> Result<(), KeypairStoreError> {
            panic!("unexpected save")
        }
    }

    impl<E, G, D, M, K> DefaultMnemonicWalletAccountKeyCreator<E, G, D, M, K>
    where
        Self: MnemonicWalletAccountKeyCreator,
    {
        fn create_test_wallet_account(
            &self,
        ) -> Result<MnemonicWalletAccount, MnemonicWalletAccountKeyCreatorError> {
            self.create(
                MnemonicWordlist::English,
                MnemonicWalletAccountCreationMode::Entropy(vec![0; 16].try_into().unwrap()),
                &MnemonicPassphrase::new("TREZOR".into()),
                &"m/44'/501'/0'/0'".parse()?,
                &VanitySearchControl::new(),
            )
        }
    }

    #[test]
    fn returns_the_saved_address_and_propagates_duplicate_errors() {
        let mnemonics = TestMnemonics::default();
        let saved = Cell::new(None);
        let derivations = Cell::new(0);
        let keys = TestKeys(|keypair: &WalletAccountKeypair| {
            if saved.get().is_some() {
                return Err(KeypairStoreError::AlreadyExists);
            }
            saved.set(Some(keypair.address()));
            Ok(())
        });
        let creator = DefaultMnemonicWalletAccountKeyCreator::new(
            FailingEntropyGenerator,
            Bip39MnemonicGenerator,
            CountingDeriver(&derivations),
            &mnemonics,
            keys,
        );
        let MnemonicWalletAccount {
            address,
            mnemonic_id,
        } = creator.create_test_wallet_account().unwrap();
        assert_eq!(derivations.get(), 1);
        assert_eq!(
            solana_keypair::Address::new_from_array(*address.value()).to_string(),
            "7zSmbu6gKkb6HB7UDPtHYjwCWuBHU1D4TpNZFm4sndQe"
        );
        let original = mnemonics.entries.borrow().clone();
        assert_eq!(original, HashSet::from([mnemonic_id]));
        assert_eq!(saved.get(), Some(address));
        assert!(matches!(
            creator.create_test_wallet_account(),
            Err(MnemonicWalletAccountKeyCreatorError::KeypairStorage(
                KeypairStoreError::AlreadyExists
            ))
        ));
        assert_eq!(*mnemonics.entries.borrow(), original);
        assert_eq!(saved.get(), Some(address));
    }

    #[test]
    fn imports_the_expected_address_and_rolls_back_only_the_duplicate_mnemonic() {
        use crate::application::wallet_account::{
            DefaultMnemonicWalletAccountKeyImporter, MnemonicWalletAccountKeyImporter,
            MnemonicWalletAccountKeyImporterError, MnemonicWalletAccountKeyWriterError,
        };
        use crate::infrastructure::bip39::mnemonic::Bip39MnemonicParser;

        let phrase = format!("{} about", ["abandon"; 11].join(" "));
        let passphrase = MnemonicPassphrase::new("TREZOR".into());
        let path = "m/44'/501'/0'/0'".parse().unwrap();
        let mnemonics = TestMnemonics::default();
        let saved = Cell::new(None);
        let derivations = Cell::new(0);
        let keys = TestKeys(|keypair: &WalletAccountKeypair| {
            if saved.get().is_some() {
                return Err(KeypairStoreError::AlreadyExists);
            }
            saved.set(Some(keypair.address()));
            Ok(())
        });
        let importer = DefaultMnemonicWalletAccountKeyImporter::new(
            Bip39MnemonicParser,
            CountingDeriver(&derivations),
            &mnemonics,
            keys,
        );
        let wallet_account = importer.import(&phrase, &passphrase, &path).unwrap();
        assert_eq!(derivations.get(), 1);
        assert_eq!(
            solana_keypair::Address::new_from_array(*wallet_account.address.value()).to_string(),
            "7zSmbu6gKkb6HB7UDPtHYjwCWuBHU1D4TpNZFm4sndQe"
        );
        assert!(matches!(
            importer.import(&phrase, &passphrase, &path),
            Err(MnemonicWalletAccountKeyImporterError::WalletAccountWrite(
                MnemonicWalletAccountKeyWriterError::KeypairStorage(
                    KeypairStoreError::AlreadyExists
                )
            ))
        ));
        assert_eq!(
            *mnemonics.entries.borrow(),
            HashSet::from([wallet_account.mnemonic_id])
        );
        assert_eq!(saved.get(), Some(wallet_account.address));
    }

    #[test]
    fn rejects_invalid_import_before_storage() {
        use crate::application::mnemonic::MnemonicParserError;
        use crate::application::wallet_account::{
            DefaultMnemonicWalletAccountKeyImporter, MnemonicWalletAccountKeyImporter,
            MnemonicWalletAccountKeyImporterError,
        };
        use crate::infrastructure::bip39::mnemonic::Bip39MnemonicParser;

        let importer = DefaultMnemonicWalletAccountKeyImporter::new(
            Bip39MnemonicParser,
            SolanaKeypairDeriver,
            UnexpectedStorage,
            UnexpectedStorage,
        );
        assert!(matches!(
            importer.import(
                &["abandon"; 12].join(" "),
                &MnemonicPassphrase::new(String::new()),
                &"m/44'/501'/0'/0'".parse().unwrap()
            ),
            Err(MnemonicWalletAccountKeyImporterError::MnemonicParsing(
                MnemonicParserError::InvalidChecksum
            ))
        ));
    }

    #[test]
    fn mnemonic_insert_failure_preserves_existing_entry_and_skips_keypair_save() {
        let mnemonics = TestMnemonics::default();
        let existing = MnemonicId { value: [0; 16] };
        mnemonics.entries.borrow_mut().insert(existing);
        let creator = DefaultMnemonicWalletAccountKeyCreator::new(
            FailingEntropyGenerator,
            Bip39MnemonicGenerator,
            SolanaKeypairDeriver,
            &mnemonics,
            UnexpectedStorage,
        );
        assert!(matches!(
            creator.create_test_wallet_account(),
            Err(MnemonicWalletAccountKeyCreatorError::MnemonicStorage(
                MnemonicStoreError::AlreadyExists
            ))
        ));
        assert_eq!(*mnemonics.entries.borrow(), HashSet::from([existing]));
    }

    #[test]
    fn cleanup_failure_reports_both_errors_and_the_mnemonic_id() {
        let mnemonics = TestMnemonics {
            fail_delete: true,
            ..Default::default()
        };
        let keys = TestKeys(|_: &WalletAccountKeypair| Err(KeypairStoreError::AlreadyExists));
        let creator = DefaultMnemonicWalletAccountKeyCreator::new(
            FailingEntropyGenerator,
            Bip39MnemonicGenerator,
            SolanaKeypairDeriver,
            &mnemonics,
            keys,
        );
        let error = creator.create_test_wallet_account().unwrap_err();
        assert!(
            matches!(error, MnemonicWalletAccountKeyCreatorError::MnemonicCleanup { id, save: KeypairStoreError::AlreadyExists, cleanup: MnemonicStoreError::Keychain(-1) } if mnemonics.entries.borrow().contains(&id))
        );
    }

    struct FailingEntropyGenerator;

    impl MnemonicEntropyGenerator for FailingEntropyGenerator {
        fn generate(
            &self,
            _: MnemonicWordCount,
        ) -> Result<MnemonicEntropy, MnemonicEntropyGeneratorError> {
            Err(MnemonicEntropyGeneratorError::Randomness)
        }
    }

    #[test]
    fn random_entropy_failure_stops_creation_before_storage() {
        let creator = DefaultMnemonicWalletAccountKeyCreator::new(
            FailingEntropyGenerator,
            Bip39MnemonicGenerator,
            SolanaKeypairDeriver,
            UnexpectedStorage,
            UnexpectedStorage,
        );
        assert!(matches!(
            creator.create(
                MnemonicWordlist::English,
                MnemonicWalletAccountCreationMode::Random(MnemonicWordCount::Words12),
                &MnemonicPassphrase::default(),
                &"m/44'/501'/0'/0'".parse().unwrap(),
                &VanitySearchControl::new(),
            ),
            Err(MnemonicWalletAccountKeyCreatorError::EntropyGeneration(
                MnemonicEntropyGeneratorError::Randomness
            ))
        ));
    }

    #[test]
    fn creates_from_the_injected_random_entropy() {
        struct FixedEntropyGenerator;
        impl MnemonicEntropyGenerator for FixedEntropyGenerator {
            fn generate(
                &self,
                count: MnemonicWordCount,
            ) -> Result<MnemonicEntropy, MnemonicEntropyGeneratorError> {
                assert_eq!(count, MnemonicWordCount::Words12);
                Ok(vec![0; 16].try_into().unwrap())
            }
        }
        let mnemonics = TestMnemonics::default();
        let creator = DefaultMnemonicWalletAccountKeyCreator::new(
            FixedEntropyGenerator,
            Bip39MnemonicGenerator,
            SolanaKeypairDeriver,
            &mnemonics,
            TestKeys(|_: &WalletAccountKeypair| Ok(())),
        );
        let wallet_account = creator
            .create(
                MnemonicWordlist::English,
                MnemonicWalletAccountCreationMode::Random(MnemonicWordCount::Words12),
                &MnemonicPassphrase::new("TREZOR".into()),
                &"m/44'/501'/0'/0'".parse().unwrap(),
                &VanitySearchControl::new(),
            )
            .unwrap();
        assert_eq!(
            solana_keypair::Address::new_from_array(*wallet_account.address.value()).to_string(),
            "7zSmbu6gKkb6HB7UDPtHYjwCWuBHU1D4TpNZFm4sndQe"
        );
    }

    #[test]
    fn vanity_retries_fresh_entropy_and_saves_only_the_matching_pair() {
        use crate::application::vanity::VanityAddressPattern;

        struct CandidateEntropies<'a>(&'a Cell<usize>, &'a VanitySearchControl);
        impl MnemonicEntropyGenerator for CandidateEntropies<'_> {
            fn generate(
                &self,
                count: MnemonicWordCount,
            ) -> Result<MnemonicEntropy, MnemonicEntropyGeneratorError> {
                assert_eq!(count, MnemonicWordCount::Words12);
                assert_eq!(self.1.active_attempts(), Some(self.0.get() as u64));
                let byte = match self.0.get() {
                    0 => 1,
                    1 => 0,
                    _ => return Err(MnemonicEntropyGeneratorError::Randomness),
                };
                self.0.set(self.0.get() + 1);
                Ok(vec![byte; 16].try_into().unwrap())
            }
        }

        let search = VanitySearchControl::new();
        let attempts = Cell::new(0);
        let mnemonics = TestMnemonics::default();
        let saved_address = Cell::new(None);
        let creator = DefaultMnemonicWalletAccountKeyCreator::new(
            CandidateEntropies(&attempts, &search),
            Bip39MnemonicGenerator,
            SolanaKeypairDeriver,
            &mnemonics,
            TestKeys(|pair: &WalletAccountKeypair| {
                assert_eq!(search.active_attempts(), None);
                assert!(saved_address.replace(Some(pair.address())).is_none());
                Ok(())
            }),
        );
        let wallet_account = creator
            .create(
                MnemonicWordlist::English,
                MnemonicWalletAccountCreationMode::Vanity {
                    word_count: MnemonicWordCount::Words12,
                    pattern: VanityAddressPattern::new("7zSm".into(), "ndQe".into()).unwrap(),
                },
                &MnemonicPassphrase::new("TREZOR".into()),
                &"m/44'/501'/0'/0'".parse().unwrap(),
                &search,
            )
            .unwrap();
        assert_eq!(attempts.get(), 2);
        assert_eq!(mnemonics.next.get(), 1);
        assert!(mnemonics
            .entries
            .borrow()
            .contains(&wallet_account.mnemonic_id));
        assert_eq!(saved_address.get(), Some(wallet_account.address));
        assert_eq!(
            solana_keypair::Address::new_from_array(*wallet_account.address.value()).to_string(),
            "7zSmbu6gKkb6HB7UDPtHYjwCWuBHU1D4TpNZFm4sndQe"
        );
    }

    #[test]
    fn generation_errors_stop_creation_before_storage() {
        use crate::application::mnemonic::{MnemonicGenerator, MnemonicGeneratorError};

        struct FailingGenerator;

        impl MnemonicGenerator for FailingGenerator {
            fn generate(
                &self,
                _: MnemonicWordlist,
                _: &MnemonicEntropy,
            ) -> Result<Mnemonic, MnemonicGeneratorError> {
                Err(MnemonicGeneratorError { actual_bytes: 0 })
            }
        }
        let creator = DefaultMnemonicWalletAccountKeyCreator::new(
            FailingEntropyGenerator,
            FailingGenerator,
            SolanaKeypairDeriver,
            UnexpectedStorage,
            UnexpectedStorage,
        );
        assert!(matches!(
            creator.create_test_wallet_account(),
            Err(MnemonicWalletAccountKeyCreatorError::MnemonicGeneration(
                MnemonicGeneratorError { actual_bytes: 0 }
            ))
        ));
    }

    #[test]
    fn derivation_errors_stop_creation_and_import_before_storage() {
        use crate::application::wallet_account::{
            DefaultMnemonicWalletAccountKeyImporter, MnemonicWalletAccountKeyImporter,
            MnemonicWalletAccountKeyImporterError,
        };
        use crate::infrastructure::bip39::mnemonic::Bip39MnemonicParser;

        struct FailingDeriver;

        impl KeypairDeriver for FailingDeriver {
            fn derive(
                &self,
                _: &Mnemonic,
                _: &MnemonicPassphrase,
                _: &DerivationPath,
            ) -> Result<WalletAccountKeypair, KeypairDeriverError> {
                Err(KeypairDeriverError::DerivationFailed)
            }
        }
        let creator = DefaultMnemonicWalletAccountKeyCreator::new(
            FailingEntropyGenerator,
            Bip39MnemonicGenerator,
            FailingDeriver,
            UnexpectedStorage,
            UnexpectedStorage,
        );
        assert!(matches!(
            creator.create_test_wallet_account(),
            Err(MnemonicWalletAccountKeyCreatorError::KeypairDerivation(
                KeypairDeriverError::DerivationFailed
            ))
        ));

        let importer = DefaultMnemonicWalletAccountKeyImporter::new(
            Bip39MnemonicParser,
            FailingDeriver,
            UnexpectedStorage,
            UnexpectedStorage,
        );
        assert!(matches!(
            importer.import(
                &format!("{} about", ["abandon"; 11].join(" ")),
                &MnemonicPassphrase::default(),
                &"m/44'/501'/0'/0'".parse().unwrap(),
            ),
            Err(MnemonicWalletAccountKeyImporterError::KeypairDerivation(
                KeypairDeriverError::DerivationFailed
            ))
        ));
    }
}
