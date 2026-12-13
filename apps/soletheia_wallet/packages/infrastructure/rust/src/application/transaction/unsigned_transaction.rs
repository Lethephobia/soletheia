/// Wire-format transaction with an empty signature slot for each required signer.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct UnsignedTransaction(Vec<u8>);

impl UnsignedTransaction {
    pub(crate) fn new(bytes: Vec<u8>) -> Self {
        Self(bytes)
    }

    pub fn value(&self) -> &[u8] {
        &self.0
    }
}
