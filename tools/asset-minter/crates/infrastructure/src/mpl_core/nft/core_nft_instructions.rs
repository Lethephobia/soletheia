use crate::mpl_inscription::mint::AssetFixture;
use mpl_core::instructions::CreateV2Builder;
use solana_address::Address;
use solana_instruction::Instruction;

pub(crate) struct CoreNftInstructions;

impl CoreNftInstructions {
    pub(crate) fn mint(
        payer: Address,
        recipient: Address,
        asset: Address,
        fixture: &AssetFixture,
    ) -> Instruction {
        CreateV2Builder::new()
            .asset(asset)
            .payer(payer)
            .owner(Some(recipient))
            .name(fixture.name.into())
            .uri(fixture.uri.clone())
            .instruction()
    }
}
