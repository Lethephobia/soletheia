use super::{NftCollection, NftStandard};
use crate::account::AccountAddress;

#[derive(Clone, Debug, Eq, PartialEq)]
pub struct NftMintRequest {
    pub standard: NftStandard,
    pub recipient: AccountAddress,
    pub collection: Option<NftCollection>,
}
