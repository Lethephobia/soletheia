#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct TokenAmount {
    pub value: u64,
}

impl TokenAmount {
    pub fn new(value: u64) -> Self {
        Self { value }
    }

    pub fn value(&self) -> u64 {
        self.value
    }
}
