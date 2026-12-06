use super::NftAssetId;
use crate::{account::AccountAddress, transaction::TransactionSignature};

#[derive(Debug)]
pub struct MintedNft {
    pub asset_id: NftAssetId,
    pub collection: Option<AccountAddress>,
    pub metadata_inscription: AccountAddress,
    pub signature: TransactionSignature,
}
