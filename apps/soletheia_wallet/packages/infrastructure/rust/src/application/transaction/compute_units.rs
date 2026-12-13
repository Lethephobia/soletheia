#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct ComputeUnits {
    pub value: u32,
}

impl ComputeUnits {
    pub const fn new(value: u32) -> Self {
        Self { value }
    }

    pub fn value(&self) -> u32 {
        self.value
    }
}
