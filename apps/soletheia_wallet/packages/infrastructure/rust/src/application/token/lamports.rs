#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Lamports(u64);

impl Lamports {
    pub fn new(value: u64) -> Self {
        Self(value)
    }

    pub fn value(&self) -> u64 {
        self.0
    }
}
