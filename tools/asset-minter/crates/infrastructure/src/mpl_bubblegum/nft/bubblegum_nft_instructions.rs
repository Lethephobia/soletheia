use crate::mpl_inscription::mint::AssetFixture;
use mpl_bubblegum::{
    LeafSchemaEvent,
    accounts::TreeConfig,
    instructions::MintV2Builder,
    types::{BubblegumEventType, Creator, LeafSchema, MetadataArgsV2, TokenStandard, Version},
    utils::get_asset_id,
};
use solana_address::Address;
use solana_instruction::Instruction;
use solana_transaction_status_client_types::{UiInnerInstructions, UiInstruction};

pub(crate) struct BubblegumNftInstructions;

impl BubblegumNftInstructions {
    // The PDA used by MintV2 to sign the CPI into MPL Core.
    const CORE_CPI_SIGNER: Address =
        Address::from_str_const("CbNY3JiXdXNE9tPNEk1aRZVEkWdj2v7kfJLNQwZZgpXk");
    const NOOP: Address = Address::from_str_const("mnoopTCrg4p8ry25e4bcWA9XZjbNjMTfgYVGGEdRsf3");

    pub(crate) fn mint(
        payer: Address,
        recipient: Address,
        tree: Address,
        fixture: &AssetFixture,
        collection: Option<Address>,
    ) -> Instruction {
        MintV2Builder::new()
            .tree_config(TreeConfig::find_pda(&tree).0)
            .merkle_tree(tree)
            .payer(payer)
            .tree_creator_or_delegate(Some(payer))
            .leaf_owner(recipient)
            .core_collection(collection)
            .collection_authority(collection.map(|_| payer))
            .mpl_core_cpi_signer(collection.map(|_| Self::CORE_CPI_SIGNER))
            .metadata(MetadataArgsV2 {
                name: fixture.name.clone(),
                symbol: fixture.symbol.into(),
                uri: fixture.uri.clone(),
                seller_fee_basis_points: AssetFixture::ROYALTY_BPS,
                primary_sale_happened: false,
                is_mutable: true,
                token_standard: Some(TokenStandard::NonFungible),
                creators: vec![Creator {
                    address: payer,
                    verified: true,
                    share: 100,
                }],
                collection,
            })
            .instruction()
    }

    pub(crate) fn minted_leaf(
        keys: &[Address],
        inner: &[UiInnerInstructions],
        tree: Address,
        recipient: Address,
    ) -> Option<Address> {
        for ix in inner.iter().flat_map(|group| &group.instructions) {
            let UiInstruction::Compiled(ix) = ix else {
                continue;
            };
            if keys.get(usize::from(ix.program_id_index)) != Some(&Self::NOOP) {
                continue;
            }
            let Ok(data) = bs58::decode(&ix.data).into_vec() else {
                continue;
            };
            // AccountCompressionEvent::ApplicationData(ApplicationDataEvent::V1).
            let Some(payload) = data.strip_prefix(&[1, 0]) else {
                continue;
            };
            let Ok(bytes) = borsh::from_slice::<Vec<u8>>(payload) else {
                continue;
            };
            if let Ok(LeafSchemaEvent {
                event_type: BubblegumEventType::LeafSchemaEvent,
                version: Version::V2,
                schema: LeafSchema::V2 {
                    id, owner, nonce, ..
                },
                ..
            }) = borsh::from_slice(&bytes)
                && owner == recipient
                && id == get_asset_id(&tree, nonce)
            {
                return Some(id);
            }
        }
        None
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use solana_transaction_status_client_types::UiCompiledInstruction;

    #[test]
    fn reads_only_the_matching_leaf_from_the_noop_program() {
        let tree = Address::from([11; 32]);
        let owner = Address::from([12; 32]);
        let nonce = 7;
        let id = get_asset_id(&tree, nonce);
        let schema = LeafSchema::V2 {
            id,
            owner,
            delegate: owner,
            nonce,
            data_hash: [0; 32],
            creator_hash: [0; 32],
            collection_hash: [0; 32],
            asset_data_hash: [0; 32],
            flags: 0,
        };
        let leaf = borsh::to_vec(&LeafSchemaEvent::new(Version::V2, schema, [0; 32])).unwrap();
        let envelope = borsh::to_vec(&(1u8, 0u8, leaf)).unwrap();
        let keys = [BubblegumNftInstructions::NOOP, mpl_bubblegum::ID];
        let encoded = UiCompiledInstruction {
            program_id_index: 0,
            data: bs58::encode(envelope).into_string(),
            accounts: vec![],
            stack_height: Some(2),
        };
        let mut inner = [UiInnerInstructions {
            index: 4,
            instructions: vec![
                UiInstruction::Compiled(UiCompiledInstruction {
                    program_id_index: 1,
                    ..encoded.clone()
                }),
                UiInstruction::Compiled(UiCompiledInstruction {
                    data: "invalid 0".into(),
                    ..encoded.clone()
                }),
            ],
        }];
        assert_eq!(
            BubblegumNftInstructions::minted_leaf(&keys, &inner, tree, owner),
            None
        );
        inner[0].instructions.push(UiInstruction::Compiled(encoded));
        assert_eq!(
            BubblegumNftInstructions::minted_leaf(&keys, &inner, tree, owner),
            Some(id)
        );
        assert_eq!(
            BubblegumNftInstructions::minted_leaf(&keys, &inner, tree, tree),
            None
        );
        assert_eq!(
            BubblegumNftInstructions::minted_leaf(&keys, &inner, owner, owner),
            None
        );
    }
}
