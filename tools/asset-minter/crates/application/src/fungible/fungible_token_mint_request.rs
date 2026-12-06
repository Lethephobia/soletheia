use crate::{
    account::AccountAddress,
    token::{TokenAmount, TokenExtension, TokenProgram},
};

#[derive(Clone, Debug, Eq, PartialEq)]
pub struct FungibleTokenMintRequest {
    pub program: TokenProgram,
    pub recipient: AccountAddress,
    pub amount: TokenAmount,
    pub extensions: Vec<TokenExtension>,
}
