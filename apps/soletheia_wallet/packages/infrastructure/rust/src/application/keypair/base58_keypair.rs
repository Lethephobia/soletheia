use std::mem;
use zeroize::Zeroizing;

/// Base58 encoding of a complete 64-byte Solana keypair.
pub struct Base58Keypair(Zeroizing<String>);

impl Base58Keypair {
    pub(crate) fn from_encoded(value: String) -> Self {
        Self(Zeroizing::new(value))
    }

    pub fn value(&self) -> &str {
        &self.0
    }

    pub fn into_string(mut self) -> String {
        mem::take(&mut self.0)
    }
}
