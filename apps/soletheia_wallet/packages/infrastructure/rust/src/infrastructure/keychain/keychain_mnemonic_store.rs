use super::keychain_item::KeychainItem;
use crate::application::storage::MnemonicStoreLoadError;
use crate::application::{
    mnemonic::{Mnemonic, MnemonicWord, MnemonicWordlist},
    storage::{MnemonicId, MnemonicStore, MnemonicStoreError},
};
use crate::infrastructure::bip39::Bip39MnemonicGenerator;
use bip39::Mnemonic as Bip39Mnemonic;
use zeroize::Zeroizing;

pub struct KeychainMnemonicStore;

impl KeychainMnemonicStore {
    const SERVICE: &str = "soletheia.wallet.mnemonic";
    const VERSION: u8 = 2;
    const WORDLISTS: [MnemonicWordlist; 10] = [
        MnemonicWordlist::English,
        MnemonicWordlist::Japanese,
        MnemonicWordlist::Korean,
        MnemonicWordlist::SimplifiedChinese,
        MnemonicWordlist::TraditionalChinese,
        MnemonicWordlist::French,
        MnemonicWordlist::Italian,
        MnemonicWordlist::Spanish,
        MnemonicWordlist::Czech,
        MnemonicWordlist::Portuguese,
    ];

    fn decode_mnemonic(data: &[u8]) -> Result<Mnemonic, MnemonicStoreLoadError> {
        let [Self::VERSION, code, phrase @ ..] = data else {
            return Err(MnemonicStoreLoadError::InvalidRecord);
        };
        let wordlist = Self::WORDLISTS
            .get(*code as usize)
            .ok_or(MnemonicStoreLoadError::InvalidRecord)?;
        let language = Bip39MnemonicGenerator::language(*wordlist);
        let phrase =
            std::str::from_utf8(phrase).map_err(|_| MnemonicStoreLoadError::InvalidRecord)?;
        let mnemonic = Bip39Mnemonic::parse_in_normalized(language, phrase)
            .map_err(|_| MnemonicStoreLoadError::InvalidRecord)?;
        Ok(Mnemonic::new(
            *wordlist,
            mnemonic
                .words()
                .map(MnemonicWord::from_validated_word)
                .collect(),
        ))
    }

    fn account_name(id: MnemonicId) -> String {
        u128::from_be_bytes(*id.value()).to_string()
    }

    // v2: user-presence-protected record, version, wordlist code, space-separated UTF-8 words.
    fn encode_mnemonic(mnemonic: &Mnemonic) -> Zeroizing<Vec<u8>> {
        let code = Self::WORDLISTS
            .iter()
            .position(|&wordlist| wordlist == mnemonic.wordlist())
            .expect("all supported wordlists have a storage code") as u8;
        let phrase = mnemonic.to_phrase();
        let mut data = Zeroizing::new(Vec::with_capacity(2 + phrase.len()));
        data.extend_from_slice(&[Self::VERSION, code]);
        data.extend_from_slice(phrase.as_bytes());
        data
    }

    fn map_load_error(error: security_framework::base::Error) -> MnemonicStoreLoadError {
        match error.code() {
            -128 => MnemonicStoreLoadError::Canceled, // errSecUserCanceled
            security_framework_sys::base::errSecItemNotFound => MnemonicStoreLoadError::NotFound,
            status => MnemonicStoreLoadError::Keychain(status),
        }
    }

    fn map_insert_error(error: security_framework::base::Error) -> MnemonicStoreError {
        match error.code() {
            security_framework_sys::base::errSecDuplicateItem => MnemonicStoreError::AlreadyExists,
            status => MnemonicStoreError::Keychain(status),
        }
    }
}

impl MnemonicStore for KeychainMnemonicStore {
    fn load(&self, id: MnemonicId) -> Result<Mnemonic, MnemonicStoreLoadError> {
        let record = KeychainItem::load(Self::SERVICE, &Self::account_name(id))
            .map_err(Self::map_load_error)?;
        Self::decode_mnemonic(&record)
    }

    fn save(&self, mnemonic: &Mnemonic) -> Result<MnemonicId, MnemonicStoreError> {
        let id = MnemonicId::new();
        KeychainItem::insert(
            Self::SERVICE,
            &Self::account_name(id),
            &Self::encode_mnemonic(mnemonic),
        )
        .map_err(Self::map_insert_error)?;
        Ok(id)
    }

    fn delete(&self, id: MnemonicId) -> Result<(), MnemonicStoreError> {
        KeychainItem::delete(Self::SERVICE, &Self::account_name(id))
            .map_err(MnemonicStoreError::Keychain)
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::application::mnemonic::{MnemonicGenerationSource, MnemonicGenerator};
    use crate::infrastructure::bip39::Bip39MnemonicGenerator;

    #[test]
    fn stores_original_utf8_words_with_their_wordlist() {
        let mnemonic = Bip39MnemonicGenerator
            .generate(
                MnemonicWordlist::Japanese,
                MnemonicGenerationSource::Entropy(vec![0; 16].try_into().unwrap()),
            )
            .unwrap();
        let mut record = KeychainMnemonicStore::encode_mnemonic(&mnemonic);
        let expected = ["あいこくしん"; 11].join(" ") + " あおぞら";

        assert_eq!(&record[..2], &[KeychainMnemonicStore::VERSION, 1]);
        assert!(&record[2..] == expected.as_bytes());
        let decoded = KeychainMnemonicStore::decode_mnemonic(&record).unwrap();
        assert_eq!(decoded.wordlist(), mnemonic.wordlist());
        assert!(decoded.words() == mnemonic.words());
        record[0] = 1;
        assert!(KeychainMnemonicStore::decode_mnemonic(&record).is_err());
    }
}
