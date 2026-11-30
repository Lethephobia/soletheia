use std::{fmt, str::FromStr};

use super::AccountAddressError;

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct AccountAddress([u8; 32]);

impl AccountAddress {
    pub fn new(bytes: [u8; 32]) -> Self {
        Self(bytes)
    }

    pub fn value(&self) -> &[u8; 32] {
        &self.0
    }
}

impl FromStr for AccountAddress {
    type Err = AccountAddressError;

    fn from_str(text: &str) -> Result<Self, Self::Err> {
        let mut bytes = [0; 32];
        let length = bs58::decode(text)
            .onto(&mut bytes)
            .map_err(|error| match error {
                bs58::decode::Error::BufferTooSmall => AccountAddressError::InvalidLength,
                _ => AccountAddressError::InvalidBase58,
            })?;
        if length != bytes.len() {
            return Err(AccountAddressError::InvalidLength);
        }
        Ok(Self(bytes))
    }
}

impl fmt::Display for AccountAddress {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&bs58::encode(self.0).into_string())
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn parses_only_full_length_base58_addresses() {
        let address = AccountAddress::new([0; 32]);
        assert_eq!(
            address.to_string().parse::<AccountAddress>().unwrap(),
            address
        );
        assert_eq!(
            "0".repeat(32).parse::<AccountAddress>(),
            Err(AccountAddressError::InvalidBase58)
        );
        for invalid in ["1".repeat(31), "1".repeat(33)] {
            assert_eq!(
                invalid.parse::<AccountAddress>(),
                Err(AccountAddressError::InvalidLength)
            );
        }
    }
}
