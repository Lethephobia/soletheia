#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct TransactionByteSize(u32);

impl TransactionByteSize {
    pub const fn new(value: u32) -> Self {
        Self(value)
    }

    pub fn value(&self) -> u32 {
        self.0
    }
}
