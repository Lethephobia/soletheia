use crate::application::account::AccountAddress;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct MintAccountAddress {
    pub value: AccountAddress,
}

impl MintAccountAddress {
    pub fn new(value: AccountAddress) -> Self {
        Self { value }
    }

    pub fn value(&self) -> AccountAddress {
        self.value
    }
}
