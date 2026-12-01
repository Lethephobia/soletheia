use crate::mpl_inscription::mint::AssetFixture;
use mpl_token_metadata::{
    accounts::{MasterEdition, Metadata, TokenRecord},
    instructions::{CreateV1Builder, MintV1Builder},
    types::{PrintSupply, TokenStandard},
};
use solana_address::Address;
use solana_instruction::Instruction;
use spl_associated_token_account_interface::address::get_associated_token_address_with_program_id;

pub(crate) struct TokenMetadataNftInstructions;

impl TokenMetadataNftInstructions {
    pub(crate) fn mint(
        payer: Address,
        recipient: Address,
        mint: Address,
        fixture: &AssetFixture,
        standard: TokenStandard,
    ) -> Vec<Instruction> {
        let token_program = spl_token_interface::ID;
        let ata = get_associated_token_address_with_program_id(&recipient, &mint, &token_program);
        let edition = MasterEdition::find_pda(&mint).0;
        let pda = Metadata::find_pda(&mint).0;
        let record = (standard == TokenStandard::ProgrammableNonFungible)
            .then(|| TokenRecord::find_pda(&mint, &ata).0);
        let create = CreateV1Builder::new()
            .mint(mint, true)
            .metadata(pda)
            .master_edition(Some(edition))
            .payer(payer)
            .authority(payer)
            .update_authority(payer, true)
            .spl_token_program(Some(token_program))
            .name(fixture.name.into())
            .symbol(fixture.symbol.into())
            .uri(fixture.uri.clone())
            .seller_fee_basis_points(0)
            .token_standard(standard)
            .print_supply(PrintSupply::Zero)
            .instruction();
        let issue = MintV1Builder::new()
            .mint(mint)
            .metadata(pda)
            .token(ata)
            .token_owner(Some(recipient))
            .token_record(record)
            .master_edition(Some(edition))
            .authority(payer)
            .payer(payer)
            .spl_token_program(token_program)
            .amount(1)
            .instruction();
        vec![create, issue]
    }
}
