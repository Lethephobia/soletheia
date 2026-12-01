use super::NftStandard;
use crate::account::AccountAddress;

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct NftMintRequest {
    pub standard: NftStandard,
    pub recipient: AccountAddress,
}
