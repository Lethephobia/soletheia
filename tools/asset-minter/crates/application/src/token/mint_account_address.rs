use std::fmt;

use crate::account::AccountAddress;

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct MintAccountAddress(AccountAddress);

impl MintAccountAddress {
    pub fn new(address: AccountAddress) -> Self {
        Self(address)
    }

    pub fn value(&self) -> &AccountAddress {
        &self.0
    }
}

impl fmt::Display for MintAccountAddress {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        self.0.fmt(f)
    }
}
