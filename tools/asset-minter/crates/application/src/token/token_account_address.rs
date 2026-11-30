use std::fmt;

use crate::account::AccountAddress;

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct TokenAccountAddress(AccountAddress);

impl TokenAccountAddress {
    pub fn new(address: AccountAddress) -> Self {
        Self(address)
    }

    pub fn value(&self) -> &AccountAddress {
        &self.0
    }
}

impl fmt::Display for TokenAccountAddress {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        self.0.fmt(f)
    }
}
