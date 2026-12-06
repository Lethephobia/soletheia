use asset_minter_application::{
    account::AccountAddress,
    mint::MinterError,
    token::{TokenAccountAddress, TokenAmount},
};
use solana_address::Address;
use solana_instruction::Instruction;
use solana_system_interface::instruction::create_account;
use spl_associated_token_account_interface::{
    address::get_associated_token_address_with_program_id,
    instruction::create_associated_token_account,
};
use spl_token_2022_interface::{
    ID as TOKEN_PROGRAM,
    instruction::{AuthorityType, initialize_mint2, mint_to_checked, set_authority},
};

use spl_token_metadata_interface::{
    instruction::initialize as initialize_metadata, state::TokenMetadata,
};

use super::Token2022MintExtensions;
use crate::mpl_inscription::mint::AssetFixture;

pub(crate) struct Token2022MintInstructions {
    pub(crate) token_account: TokenAccountAddress,
    pub(crate) instructions: Vec<Instruction>,
}

impl Token2022MintInstructions {
    pub(crate) fn metadata(mint: Address, payer: Address, fixture: &AssetFixture) -> TokenMetadata {
        TokenMetadata {
            update_authority: payer.into(),
            mint,
            name: fixture.name.clone(),
            symbol: fixture.symbol.into(),
            uri: fixture.uri.clone(),
            additional_metadata: Vec::new(),
        }
    }

    pub(crate) fn nft(
        payer: &Address,
        metadata: &TokenMetadata,
        recipient: &Address,
        rent: u64,
        extensions: Token2022MintExtensions,
    ) -> Result<Vec<Instruction>, MinterError> {
        let mut instructions = Self::new(
            payer,
            metadata,
            recipient,
            TokenAmount::ONE_INDIVISIBLE,
            rent,
            extensions,
        )?
        .instructions;
        instructions.push(
            set_authority(
                &TOKEN_PROGRAM,
                &metadata.mint,
                None,
                AuthorityType::MintTokens,
                payer,
                &[],
            )
            .map_err(MinterError::preparation)?,
        );
        Ok(instructions)
    }

    pub(crate) fn new(
        payer: &Address,
        metadata: &TokenMetadata,
        recipient: &Address,
        amount: TokenAmount,
        rent: u64,
        extensions: Token2022MintExtensions,
    ) -> Result<Self, MinterError> {
        let mint = &metadata.mint;
        let ata = get_associated_token_address_with_program_id(recipient, mint, &TOKEN_PROGRAM);
        let decimals = amount.decimals().value();
        let mut instructions = vec![create_account(
            payer,
            mint,
            rent,
            extensions.space as u64,
            &TOKEN_PROGRAM,
        )];
        instructions.extend(extensions.instructions);
        instructions.extend([
            initialize_mint2(&TOKEN_PROGRAM, mint, payer, None, decimals)
                .map_err(MinterError::preparation)?,
            initialize_metadata(
                &TOKEN_PROGRAM,
                mint,
                payer,
                mint,
                payer,
                metadata.name.clone(),
                metadata.symbol.clone(),
                metadata.uri.clone(),
            ),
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
        ]);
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
    use spl_token_2022_interface::{extension::metadata_pointer, instruction::TokenInstruction};

    #[test]
    fn creates_a_mint_and_issues_the_checked_amount_to_the_recipients_token_2022_ata() {
        let payer = Address::from([1; 32]);
        let mint = Address::from([2; 32]);
        let recipient = Address::from([3; 32]);
        let amount = TokenAmount::from_ui_amount("12.345", TokenDecimals::new(6)).unwrap();
        let metadata = TokenMetadata {
            mint,
            name: "Fern".into(),
            symbol: "FERN".into(),
            uri: "https://example.test/metadata".into(),
            ..TokenMetadata::default()
        };
        let extensions = Token2022MintExtensions::new(&payer, &mint, &[]).unwrap();
        let space = extensions.space;
        let plan = Token2022MintInstructions::new(
            &payer, &metadata, &recipient, amount, 12345, extensions,
        )
        .unwrap();
        let [create, pointer, initialize, init_metadata, associate, issue]: [Instruction; 6] =
            plan.instructions.try_into().unwrap();
        let ata = Address::from(*plan.token_account.value().value());
        assert_eq!(
            create,
            create_account(&payer, &mint, 12345, space as u64, &TOKEN_PROGRAM)
        );
        assert_eq!(
            pointer,
            metadata_pointer::instruction::initialize(
                &TOKEN_PROGRAM,
                &mint,
                Some(payer),
                Some(mint)
            )
            .unwrap()
        );
        assert_eq!(
            init_metadata,
            initialize_metadata(
                &TOKEN_PROGRAM,
                &mint,
                &payer,
                &mint,
                &payer,
                metadata.name,
                metadata.symbol,
                metadata.uri
            )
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
