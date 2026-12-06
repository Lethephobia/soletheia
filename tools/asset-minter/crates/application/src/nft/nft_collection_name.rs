use std::str::FromStr;

use super::NftCollectionNameError;

#[derive(Clone, Debug, Eq, PartialEq)]
pub struct NftCollectionName(String);

impl NftCollectionName {
    // Keep collection names portable between Token Metadata and Core.
    const MAX_BYTES: usize = 32;

    pub fn value(&self) -> &str {
        &self.0
    }
}

impl FromStr for NftCollectionName {
    type Err = NftCollectionNameError;

    fn from_str(text: &str) -> Result<Self, Self::Err> {
        let text = text.trim();
        if text.is_empty() || text.len() > Self::MAX_BYTES || text.contains(char::is_control) {
            return Err(NftCollectionNameError);
        }
        Ok(Self(text.to_owned()))
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn validates_utf8_bytes_and_trims_the_collection_name() {
        assert_eq!(
            " Fern ".parse::<NftCollectionName>().unwrap().value(),
            "Fern"
        );
        for invalid in ["   ", "A\0B", &"花".repeat(11)] {
            assert!(invalid.parse::<NftCollectionName>().is_err());
        }
    }
}
