use std::fmt;

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct TransactionSignature([u8; 64]);

impl TransactionSignature {
    pub fn new(bytes: [u8; 64]) -> Self {
        Self(bytes)
    }

    pub fn value(&self) -> &[u8; 64] {
        &self.0
    }
}

impl fmt::Display for TransactionSignature {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&bs58::encode(self.0).into_string())
    }
}
