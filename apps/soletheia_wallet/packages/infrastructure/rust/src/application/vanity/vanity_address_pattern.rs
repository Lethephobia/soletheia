use super::VanityAddressPatternError;
use crate::application::account::AccountAddress;
use solana_keypair::Address;

#[flutter_rust_bridge::frb(opaque)]
pub struct VanityAddressPattern {
    prefix: String,
    suffix: String,
}

impl VanityAddressPattern {
    const MAX_LENGTH: usize = 44;
    const ALPHABET: &[u8] = b"123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz";

    #[flutter_rust_bridge::frb(sync)]
    pub fn new(prefix: String, suffix: String) -> Result<Self, VanityAddressPatternError> {
        if prefix.is_empty() && suffix.is_empty() {
            return Err(VanityAddressPatternError::Empty);
        }
        for part in [&prefix, &suffix] {
            if part.len() > Self::MAX_LENGTH {
                return Err(VanityAddressPatternError::TooLong);
            }
            if !part.bytes().all(|byte| Self::ALPHABET.contains(&byte)) {
                return Err(VanityAddressPatternError::InvalidCharacters);
            }
        }
        Ok(Self { prefix, suffix })
    }

    #[flutter_rust_bridge::frb(ignore)]
    pub(crate) fn matches(&self, address: AccountAddress) -> bool {
        let encoded = Address::new_from_array(*address.value()).to_string();
        encoded.starts_with(&self.prefix) && encoded.ends_with(&self.suffix)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn rejects_empty_oversized_and_non_base58_parts() {
        for (prefix, suffix, error) in [
            ("", "", VanityAddressPatternError::Empty),
            ("x", "0", VanityAddressPatternError::InvalidCharacters),
            ("O", "", VanityAddressPatternError::InvalidCharacters),
            ("", &"1".repeat(45), VanityAddressPatternError::TooLong),
        ] {
            assert_eq!(
                VanityAddressPattern::new(prefix.into(), suffix.into()).err(),
                Some(error)
            );
        }
    }

    #[test]
    fn matches_both_ends_case_sensitively_including_leading_zero_bytes() {
        let address = AccountAddress::new([1; 32]);
        let encoded = Address::new_from_array(*address.value()).to_string();
        let prefix = &encoded[..5];
        let suffix = &encoded[encoded.len() - 5..];
        for (start, end, expected) in [
            (prefix, "", true),
            ("", suffix, true),
            (prefix, suffix, true),
            ("z", suffix, false),
            (prefix, "Z", false),
            (&prefix.to_ascii_lowercase(), suffix, false),
        ] {
            assert_eq!(
                VanityAddressPattern::new(start.into(), end.into())
                    .unwrap()
                    .matches(address),
                expected
            );
        }
        let leading_ones = VanityAddressPattern::new("11".into(), "11".into()).unwrap();
        assert!(leading_ones.matches(AccountAddress::new([0; 32])));
    }
}
