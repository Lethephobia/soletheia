use crate::application::account::AccountAddress;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct NftAssetId {
    pub value: AccountAddress,
}

impl NftAssetId {
    pub fn new(value: AccountAddress) -> Self {
        Self { value }
    }

    pub fn value(&self) -> AccountAddress {
        self.value
    }
}
