use crate::{
    account::AccountAddress,
    token::{MintAccountAddress, TokenAccountAddress},
    transaction::TransactionSignature,
};

#[derive(Debug)]
pub struct MintedFungibleToken {
    pub mint: MintAccountAddress,
    pub token_account: TokenAccountAddress,
    pub signature: TransactionSignature,
    pub metadata_inscription: AccountAddress,
}
