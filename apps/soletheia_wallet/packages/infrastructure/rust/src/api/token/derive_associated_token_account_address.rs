use crate::application::{
    account::AccountAddress,
    token::{
        AssociatedTokenAccountAddressDeriver, MintAccountAddress, TokenAccountAddress, TokenProgram,
    },
};
use crate::infrastructure::solana::token::SolanaAssociatedTokenAccountAddressDeriver;

#[flutter_rust_bridge::frb(sync)]
pub fn derive_associated_token_account_address(
    wallet: AccountAddress,
    mint: MintAccountAddress,
    token_program: TokenProgram,
) -> TokenAccountAddress {
    SolanaAssociatedTokenAccountAddressDeriver.derive(wallet, mint, token_program)
}
