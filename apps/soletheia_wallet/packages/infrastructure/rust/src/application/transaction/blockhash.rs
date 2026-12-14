#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Blockhash {
    pub value: [u8; 32],
}

impl Blockhash {
    pub fn new(value: [u8; 32]) -> Self {
        Self { value }
    }

    pub fn value(&self) -> [u8; 32] {
        self.value
    }
}
