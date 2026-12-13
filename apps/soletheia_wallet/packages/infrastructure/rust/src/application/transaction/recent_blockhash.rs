#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct RecentBlockhash([u8; 32]);

impl RecentBlockhash {
    pub fn new(value: [u8; 32]) -> Self {
        Self(value)
    }

    pub fn value(&self) -> [u8; 32] {
        self.0
    }
}
