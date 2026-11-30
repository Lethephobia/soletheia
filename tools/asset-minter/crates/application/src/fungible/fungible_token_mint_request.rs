use crate::{
    account::AccountAddress,
    token::{TokenAmount, TokenProgram},
};

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct FungibleTokenMintRequest {
    pub program: TokenProgram,
    pub recipient: AccountAddress,
    pub amount: TokenAmount,
}
