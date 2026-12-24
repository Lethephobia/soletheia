use super::{MintAccountAddress, TokenAccountAddress, TokenProgram};
use crate::application::account::AccountAddress;

pub trait AssociatedTokenAccountAddressDeriver {
    fn derive(
        &self,
        wallet: AccountAddress,
        mint: MintAccountAddress,
        token_program: TokenProgram,
    ) -> TokenAccountAddress;
}
