use super::NftCollectionName;
use crate::account::AccountAddress;

#[derive(Clone, Debug, Eq, PartialEq)]
pub enum NftCollection {
    Create(NftCollectionName),
    Existing(AccountAddress),
}
