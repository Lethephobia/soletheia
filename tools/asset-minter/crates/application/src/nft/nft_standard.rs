use crate::account::AccountAddress;

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum NftStandard {
    Token2022,
    TokenMetadata,
    ProgrammableTokenMetadata,
    Core,
    BubblegumV2 { merkle_tree: AccountAddress },
}
