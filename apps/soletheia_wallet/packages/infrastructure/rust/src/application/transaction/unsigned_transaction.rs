/// Wire-format transaction with an empty signature slot for each required signer.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct UnsignedTransaction {
    pub value: Vec<u8>,
}

impl UnsignedTransaction {
    pub(crate) fn new(bytes: Vec<u8>) -> Self {
        Self { value: bytes }
    }

    pub fn value(&self) -> &[u8] {
        &self.value
    }
}
