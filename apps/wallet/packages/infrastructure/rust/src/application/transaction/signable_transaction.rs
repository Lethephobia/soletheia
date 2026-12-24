/// Wire-format transaction awaiting one or more signatures.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct SignableTransaction {
    pub value: Vec<u8>,
}

impl SignableTransaction {
    pub(crate) fn new(bytes: Vec<u8>) -> Self {
        Self { value: bytes }
    }

    pub fn value(&self) -> &[u8] {
        &self.value
    }
}
