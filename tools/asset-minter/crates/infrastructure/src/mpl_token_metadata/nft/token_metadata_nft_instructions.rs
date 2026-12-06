use crate::mpl_inscription::mint::AssetFixture;
use mpl_token_metadata::{
    accounts::{MasterEdition, Metadata, TokenRecord},
    instructions::{CreateV1Builder, MintV1Builder, VerifyCollectionV1Builder},
    types::{Collection, CollectionDetails, Creator, PrintSupply, TokenStandard},
};
use solana_address::Address;
use solana_instruction::Instruction;
use spl_associated_token_account_interface::address::get_associated_token_address_with_program_id;

pub(crate) struct TokenMetadataNftInstructions;

impl TokenMetadataNftInstructions {
    pub(crate) fn collection(
        payer: Address,
        mint: Address,
        fixture: &AssetFixture,
    ) -> Vec<Instruction> {
        let mut create = CreateV1Builder::new();
        create
            .collection_details(CollectionDetails::V1 { size: 0 })
            .seller_fee_basis_points(0);
        Self::issue(
            payer,
            payer,
            mint,
            fixture,
            TokenStandard::NonFungible,
            create,
        )
    }

    pub(crate) fn mint(
        payer: Address,
        recipient: Address,
        mint: Address,
        fixture: &AssetFixture,
        standard: TokenStandard,
        collection: Option<Address>,
    ) -> Vec<Instruction> {
        let mut create = CreateV1Builder::new();
        create
            .seller_fee_basis_points(AssetFixture::ROYALTY_BPS)
            .creators(vec![Creator {
                address: payer,
                verified: true,
                share: 100,
            }]);
        if let Some(key) = collection {
            create.collection(Collection {
                key,
                verified: false,
            });
        }
        let mut instructions = Self::issue(payer, recipient, mint, fixture, standard, create);
        if let Some(key) = collection {
            instructions.push(
                VerifyCollectionV1Builder::new()
                    .authority(payer)
                    .metadata(Metadata::find_pda(&mint).0)
                    .collection_mint(key)
                    .collection_metadata(Some(Metadata::find_pda(&key).0))
                    .collection_master_edition(Some(MasterEdition::find_pda(&key).0))
                    .instruction(),
            );
        }
        instructions
    }

    fn issue(
        payer: Address,
        recipient: Address,
        mint: Address,
        fixture: &AssetFixture,
        standard: TokenStandard,
        mut builder: CreateV1Builder,
    ) -> Vec<Instruction> {
        let token_program = spl_token_interface::ID;
        let ata = get_associated_token_address_with_program_id(&recipient, &mint, &token_program);
        let edition = MasterEdition::find_pda(&mint).0;
        let pda = Metadata::find_pda(&mint).0;
        let record = (standard == TokenStandard::ProgrammableNonFungible)
            .then(|| TokenRecord::find_pda(&mint, &ata).0);
        let create = builder
            .mint(mint, true)
            .metadata(pda)
            .master_edition(Some(edition))
            .payer(payer)
            .authority(payer)
            .update_authority(payer, true)
            .spl_token_program(Some(token_program))
            .name(fixture.name.clone())
            .symbol(fixture.symbol.into())
            .uri(fixture.uri.clone())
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
