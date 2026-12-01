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
    extension::{ExtensionType, Length, metadata_pointer},
    instruction::{AuthorityType, initialize_mint2, mint_to_checked, set_authority},
    state::Mint,
};

use spl_token_metadata_interface::{
    instruction::initialize as initialize_metadata, state::TokenMetadata,
};

use crate::mpl_inscription::mint::AssetFixture;

pub(crate) struct Token2022MintInstructions {
    pub(crate) token_account: TokenAccountAddress,
    pub(crate) instructions: [Instruction; 6],
}

impl Token2022MintInstructions {
    pub(crate) fn metadata(mint: Address, payer: Address, fixture: &AssetFixture) -> TokenMetadata {
        TokenMetadata {
            update_authority: payer.into(),
            mint,
            name: fixture.name.into(),
            symbol: fixture.symbol.into(),
            uri: fixture.uri.clone(),
            additional_metadata: Vec::new(),
        }
    }

    fn pointer_space() -> Result<usize, MinterError> {
        ExtensionType::try_calculate_account_len::<Mint>(&[ExtensionType::MetadataPointer])
            .map_err(MinterError::preparation)
    }

    pub(crate) fn rent_space(metadata: &TokenMetadata) -> Result<usize, MinterError> {
        // Initialize the fixed-size pointer first. Token-2022 reallocates the mint
        // for its metadata later in the same transaction and needs the rent upfront.
        Ok(Self::pointer_space()?
            + size_of::<ExtensionType>()
            + size_of::<Length>()
            + borsh::object_length(metadata).map_err(MinterError::preparation)?)
    }

    pub(crate) fn nft(
        payer: &Address,
        metadata: &TokenMetadata,
        recipient: &Address,
        rent: u64,
    ) -> Result<Vec<Instruction>, MinterError> {
        let mut instructions = Self::new(
            payer,
            metadata,
            recipient,
            TokenAmount::ONE_INDIVISIBLE,
            rent,
        )?
        .instructions
        .to_vec();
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
    ) -> Result<Self, MinterError> {
        let mint = &metadata.mint;
        let ata = get_associated_token_address_with_program_id(recipient, mint, &TOKEN_PROGRAM);
        let decimals = amount.decimals().value();
        let instructions = [
            create_account(
                payer,
                mint,
                rent,
                Self::pointer_space()? as u64,
                &TOKEN_PROGRAM,
            ),
            metadata_pointer::instruction::initialize(
                &TOKEN_PROGRAM,
                mint,
                Some(*payer),
                Some(*mint),
            )
            .map_err(MinterError::preparation)?,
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
        let metadata = TokenMetadata {
            mint,
            name: "Fern".into(),
            symbol: "FERN".into(),
            uri: "https://example.test/metadata".into(),
            ..TokenMetadata::default()
        };
        let plan =
            Token2022MintInstructions::new(&payer, &metadata, &recipient, amount, 12345).unwrap();
        let [create, pointer, initialize, init_metadata, associate, issue] = plan.instructions;
        let ata = Address::from(*plan.token_account.value().value());
        assert_eq!(
            create,
            create_account(
                &payer,
                &mint,
                12345,
                Token2022MintInstructions::pointer_space().unwrap() as u64,
                &TOKEN_PROGRAM
            )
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
