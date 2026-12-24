#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct TokenDecimals {
    pub value: u8,
}

impl TokenDecimals {
    pub fn new(value: u8) -> Self {
        Self { value }
    }

    pub fn value(&self) -> u8 {
        self.value
    }
}
