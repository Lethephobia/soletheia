use crate::mpl_inscription::mint::AssetFixture;
use mpl_core::{
    instructions::{CreateCollectionV2Builder, CreateV2Builder},
    types::{BubblegumV2, Creator, Plugin, PluginAuthorityPair, Royalties, RuleSet},
};
use solana_address::Address;
use solana_instruction::Instruction;

pub(crate) struct CoreNftInstructions;

impl CoreNftInstructions {
    pub(crate) fn collection(
        payer: Address,
        collection: Address,
        fixture: &AssetFixture,
    ) -> Instruction {
        CreateCollectionV2Builder::new()
            .collection(collection)
            .payer(payer)
            .update_authority(Some(payer))
            .name(fixture.name.clone())
            .uri(fixture.uri.clone())
            .plugins(vec![PluginAuthorityPair {
                plugin: Plugin::BubblegumV2(BubblegumV2 {}),
                authority: None,
            }])
            .instruction()
    }

    pub(crate) fn mint(
        payer: Address,
        recipient: Address,
        asset: Address,
        fixture: &AssetFixture,
        collection: Option<Address>,
    ) -> Instruction {
        CreateV2Builder::new()
            .asset(asset)
            .payer(payer)
            .owner(Some(recipient))
            .collection(collection)
            .authority(Some(payer))
            .plugins(vec![PluginAuthorityPair {
                plugin: Plugin::Royalties(Royalties {
                    basis_points: AssetFixture::ROYALTY_BPS,
                    creators: vec![Creator {
                        address: payer,
                        percentage: 100,
                    }],
                    rule_set: RuleSet::None,
                }),
                authority: None,
            }])
            .name(fixture.name.clone())
            .uri(fixture.uri.clone())
            .instruction()
    }
}
