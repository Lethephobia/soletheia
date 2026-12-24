/// Wire-format transaction with all required signatures populated.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct SignedTransaction {
    pub(crate) value: Vec<u8>,
}

impl SignedTransaction {
    pub(crate) fn new(bytes: Vec<u8>) -> Self {
        Self { value: bytes }
    }

    pub fn value(&self) -> &[u8] {
        &self.value
    }
}
