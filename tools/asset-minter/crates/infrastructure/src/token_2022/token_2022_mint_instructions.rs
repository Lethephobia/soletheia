use asset_minter_application::{
    account::AccountAddress,
    mint::MinterError,
    token::{TokenAccountAddress, TokenAmount},
};
use solana_address::Address;
use solana_instruction::Instruction;
use solana_program_pack::Pack;
use solana_system_interface::instruction::create_account;
use spl_associated_token_account_interface::{
    address::get_associated_token_address_with_program_id,
    instruction::create_associated_token_account,
};
use spl_token_2022_interface::{
    ID as TOKEN_PROGRAM,
    instruction::{initialize_mint2, mint_to_checked},
    state::Mint,
};

pub(crate) struct Token2022MintInstructions {
    pub(crate) token_account: TokenAccountAddress,
    pub(crate) instructions: [Instruction; 4],
}

impl Token2022MintInstructions {
    pub(crate) const MINT_SPACE: usize = Mint::LEN;

    pub(crate) fn new(
        payer: &Address,
        mint: &Address,
        recipient: &Address,
        amount: TokenAmount,
        rent: u64,
    ) -> Result<Self, MinterError> {
        let ata = get_associated_token_address_with_program_id(recipient, mint, &TOKEN_PROGRAM);
        let decimals = amount.decimals().value();
        let instructions = [
            create_account(payer, mint, rent, Self::MINT_SPACE as u64, &TOKEN_PROGRAM),
            initialize_mint2(&TOKEN_PROGRAM, mint, payer, None, decimals)
                .map_err(MinterError::preparation)?,
            create_associated_token_account(payer, recipient, mint, &TOKEN_PROGRAM),
            mint_to_checked(
                &TOKEN_PROGRAM,
                mint,
                &ata,
                payer,
                &[],
                amount.base_units(),
                decimals,
            )
            .map_err(MinterError::preparation)?,
        ];
        Ok(Self {
            token_account: TokenAccountAddress::new(AccountAddress::new(ata.to_bytes())),
            instructions,
        })
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use asset_minter_application::token::TokenDecimals;
    use spl_token_2022_interface::instruction::TokenInstruction;

    #[test]
    fn creates_a_mint_and_issues_the_checked_amount_to_the_recipients_token_2022_ata() {
        let payer = Address::from([1; 32]);
        let mint = Address::from([2; 32]);
        let recipient = Address::from([3; 32]);
        let amount = TokenAmount::from_ui_amount("12.345", TokenDecimals::new(6)).unwrap();
        let plan =
            Token2022MintInstructions::new(&payer, &mint, &recipient, amount, 12345).unwrap();
        let [create, initialize, associate, issue] = plan.instructions;
        let ata = Address::from(*plan.token_account.value().value());
        assert_eq!(
            create,
            create_account(&payer, &mint, 12345, Mint::LEN as u64, &TOKEN_PROGRAM)
        );
        assert_eq!(initialize.program_id, TOKEN_PROGRAM);
        assert_eq!(initialize.accounts[0].pubkey, mint);
        assert!(
            matches!(TokenInstruction::unpack(&initialize.data).unwrap(),
            TokenInstruction::InitializeMint2 { mint_authority, freeze_authority, decimals: 6 }
                if mint_authority == payer && freeze_authority.is_none())
        );
        assert_eq!(
            ata,
            get_associated_token_address_with_program_id(&recipient, &mint, &TOKEN_PROGRAM)
        );
        assert_eq!(associate.accounts[1].pubkey, ata);
        assert_eq!(associate.accounts[2].pubkey, recipient);
        assert_eq!(associate.accounts[5].pubkey, TOKEN_PROGRAM);
        assert_eq!(issue.program_id, TOKEN_PROGRAM);
        assert_eq!(issue.accounts[0].pubkey, mint);
        assert_eq!(issue.accounts[1].pubkey, ata);
        assert_eq!(issue.accounts[2].pubkey, payer);
        assert!(issue.accounts[2].is_signer);
        assert!(matches!(
            TokenInstruction::unpack(&issue.data).unwrap(),
            TokenInstruction::MintToChecked {
                amount: 12_345_000,
                decimals: 6
            }
        ));
    }
}
