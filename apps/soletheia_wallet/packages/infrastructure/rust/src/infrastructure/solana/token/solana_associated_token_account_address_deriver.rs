use crate::application::{
    account::AccountAddress,
    token::{
        AssociatedTokenAccountAddressDeriver, MintAccountAddress, TokenAccountAddress, TokenProgram,
    },
};
use solana_address::Address;
use spl_associated_token_account_interface::address::get_associated_token_address_with_program_id;

pub struct SolanaAssociatedTokenAccountAddressDeriver;

impl AssociatedTokenAccountAddressDeriver for SolanaAssociatedTokenAccountAddressDeriver {
    fn derive(
        &self,
        wallet: AccountAddress,
        mint: MintAccountAddress,
        token_program: TokenProgram,
    ) -> TokenAccountAddress {
        let address = get_associated_token_address_with_program_id(
            &Address::from(*wallet.value()),
            &Address::from(*mint.value().value()),
            &Address::from(*token_program.address().value()),
        );
        TokenAccountAddress::new(AccountAddress::new(address.to_bytes()))
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn derives_for_each_token_program() {
        let wallet = AccountAddress::new([0; 32]);
        let mint = MintAccountAddress::new(AccountAddress::new(
            Address::from_str_const("So11111111111111111111111111111111111111112").to_bytes(),
        ));
        for (program, expected) in [
            (
                TokenProgram::Original,
                "aqxoAhCwpy3oB1BpNw9hL1HdLYLgPpbPjzxDrrQj3Fs",
            ),
            (
                TokenProgram::Token2022,
                "2sZUUBGq1i6aE47ZoxCaCW89jmYm2EXLPPmNMgMDXHMS",
            ),
        ] {
            let actual = SolanaAssociatedTokenAccountAddressDeriver.derive(wallet, mint, program);
            assert_eq!(
                *actual.value().value(),
                Address::from_str_const(expected).to_bytes()
            );
        }
    }
}
