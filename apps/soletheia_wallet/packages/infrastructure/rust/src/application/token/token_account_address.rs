use crate::application::account::AccountAddress;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct TokenAccountAddress {
    pub value: AccountAddress,
}

impl TokenAccountAddress {
    pub fn new(value: AccountAddress) -> Self {
        Self { value }
    }

    pub fn value(&self) -> AccountAddress {
        self.value
    }
}
