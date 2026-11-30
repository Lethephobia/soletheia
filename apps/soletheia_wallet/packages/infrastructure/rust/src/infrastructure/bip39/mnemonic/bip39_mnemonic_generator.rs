use crate::application::mnemonic::{
    Mnemonic, MnemonicEntropy, MnemonicGenerator, MnemonicGeneratorError, MnemonicWord,
    MnemonicWordlist,
};

pub struct Bip39MnemonicGenerator;

impl Bip39MnemonicGenerator {
    pub(in crate::infrastructure) fn language(wordlist: MnemonicWordlist) -> ::bip39::Language {
        use ::bip39::Language;

        match wordlist {
            MnemonicWordlist::English => Language::English,
            MnemonicWordlist::Japanese => Language::Japanese,
            MnemonicWordlist::Korean => Language::Korean,
            MnemonicWordlist::SimplifiedChinese => Language::SimplifiedChinese,
            MnemonicWordlist::TraditionalChinese => Language::TraditionalChinese,
            MnemonicWordlist::French => Language::French,
            MnemonicWordlist::Italian => Language::Italian,
            MnemonicWordlist::Spanish => Language::Spanish,
            MnemonicWordlist::Czech => Language::Czech,
            MnemonicWordlist::Portuguese => Language::Portuguese,
        }
    }
}

impl MnemonicGenerator for Bip39MnemonicGenerator {
    fn generate(
        &self,
        wordlist: MnemonicWordlist,
        entropy: &MnemonicEntropy,
    ) -> Result<Mnemonic, MnemonicGeneratorError> {
        let phrase = ::bip39::Mnemonic::from_entropy_in(Self::language(wordlist), entropy.value())
            .map_err(|_| MnemonicGeneratorError {
                actual_bytes: entropy.value().len(),
            })?;

        Ok(Mnemonic::new(
            wordlist,
            phrase
                .words()
                .map(MnemonicWord::from_validated_word)
                .collect(),
        ))
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use MnemonicWordlist::*;

    #[test]
    fn matches_published_zero_entropy_vectors() {
        for (language, first, last) in [
            (English, "abandon", "about"),
            (Japanese, "あいこくしん", "あおぞら"),
        ] {
            let phrase = Bip39MnemonicGenerator
                .generate(language, &vec![0; 16].try_into().unwrap())
                .unwrap();
            let mut expected = vec![first; 11];
            expected.push(last);
            assert!(phrase.words().iter().map(MnemonicWord::value).eq(expected));
        }
    }

    #[test]
    fn generates_valid_phrases_for_every_word_count_and_wordlist() {
        for language in [
            English,
            Japanese,
            Korean,
            SimplifiedChinese,
            TraditionalChinese,
            French,
            Italian,
            Spanish,
            Czech,
            Portuguese,
        ] {
            for (bytes, words) in [(16, 12), (20, 15), (24, 18), (28, 21), (32, 24)] {
                let entropy = MnemonicEntropy::new(vec![0xa5; bytes]).unwrap();
                let phrase = Bip39MnemonicGenerator.generate(language, &entropy).unwrap();
                let parsed = ::bip39::Mnemonic::parse_in(
                    Bip39MnemonicGenerator::language(language),
                    phrase.to_phrase().as_str(),
                )
                .unwrap();
                assert_eq!(parsed.word_count(), words);
                assert!(parsed.to_entropy() == entropy.value());
            }
        }
    }
}
