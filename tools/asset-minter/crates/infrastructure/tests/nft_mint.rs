use std::{error::Error, thread, time::Duration};

use asset_minter_application::{
    account::AccountAddress,
    mint::{Minter, MinterError},
    nft::{NftMintRequest, NftStandard},
};
use asset_minter_infrastructure::solana::mint::SolanaNftMinter;
use mpl_bubblegum::{
    accounts::TreeConfig, instructions::CreateTreeConfigV2Builder, utils::get_asset_id,
};
use mpl_core::accounts::BaseAssetV1;
use mpl_token_metadata::{
    accounts::{Metadata, TokenRecord},
    types::TokenStandard,
};
use solana_address::Address;
use solana_commitment_config::CommitmentConfig;
use solana_keypair::Keypair;
use solana_rpc_client::rpc_client::RpcClient;
use solana_signer::Signer;
use solana_system_interface::instruction::create_account;
use solana_transaction::Transaction;
use spl_associated_token_account_interface::address::get_associated_token_address_with_program_id;
use spl_token_2022_interface::{
    extension::{BaseStateWithExtensions, StateWithExtensions},
    state::Mint,
};
use spl_token_metadata_interface::state::TokenMetadata;

type TestResult<T> = Result<T, Box<dyn Error>>;

fn create_tree(rpc: &RpcClient, payer: &Keypair) -> TestResult<Address> {
    let tree = Keypair::new();
    let address = tree.pubkey();
    let compression = Address::from_str_const("mcmt6YrQEMKw8Mw43FmpRLmf7BqRnFMKmAcbxE3xkAW");
    // Header + counters + 8 change logs and the rightmost path, at depth 3 with no canopy.
    let space = 56 + 24 + 9 * (4 * 32 + 8);
    let create = create_account(
        &payer.pubkey(),
        &address,
        rpc.get_minimum_balance_for_rent_exemption(space)?,
        space as u64,
        &compression,
    );
    let initialize = CreateTreeConfigV2Builder::new()
        .tree_config(TreeConfig::find_pda(&address).0)
        .merkle_tree(address)
        .payer(payer.pubkey())
        .tree_creator(Some(payer.pubkey()))
        .max_depth(3)
        .max_buffer_size(8)
        .public(false)
        .instruction();
    let tx = Transaction::new_signed_with_payer(
        &[create, initialize],
        Some(&payer.pubkey()),
        &[payer, &tree],
        rpc.get_latest_blockhash()?,
    );
    rpc.send_and_confirm_transaction(&tx)?;
    Ok(address)
}

#[test]
#[ignore = "requires a local validator with funded faucet, Metaplex programs and inscription shards"]
fn issues_all_standards_to_a_separate_recipient() -> TestResult<()> {
    let port: u16 = std::env::var("ASSET_MINTER_TEST_RPC_PORT")
        .unwrap_or_else(|_| "8899".into())
        .parse()?;
    let url = format!("http://127.0.0.1:{port}");
    let rpc = RpcClient::new_with_commitment(url.clone(), CommitmentConfig::confirmed());
    let payer = Keypair::new();
    let airdrop = rpc.request_airdrop(&payer.pubkey(), 1_000_000_000)?;
    for _ in 0..40 {
        if rpc.confirm_transaction(&airdrop)? {
            break;
        }
        thread::sleep(Duration::from_millis(250));
    }
    let tree = create_tree(&rpc, &payer)?;
    let minter = SolanaNftMinter::new(url, payer);
    let recipient = Keypair::new().pubkey();
    let compressed = NftStandard::BubblegumV2 {
        merkle_tree: AccountAddress::new(tree.to_bytes()),
    };
    let mut nonce = 0;
    for standard in [
        NftStandard::Token2022,
        NftStandard::TokenMetadata,
        NftStandard::ProgrammableTokenMetadata,
        NftStandard::Core,
        compressed,
        compressed,
    ] {
        let nft = minter.mint(NftMintRequest {
            standard,
            recipient: AccountAddress::new(recipient.to_bytes()),
        })?;
        let id = Address::from(*nft.asset_id.value().value());
        let inscription = Address::from(*nft.metadata_inscription.value());
        let uri = format!("https://igw.metaplex.com/localnet/{inscription}");
        let json: serde_json::Value = serde_json::from_slice(&rpc.get_account_data(&inscription)?)?;
        let image = json["image"]
            .as_str()
            .ok_or("missing image")?
            .parse::<Address>()?;
        assert!(
            rpc.get_account_data(&image)?
                .starts_with(b"\x89PNG\r\n\x1a\n")
        );

        let program = match standard {
            NftStandard::Token2022 => {
                let mint = rpc.get_account(&id)?;
                assert_eq!(mint.owner, spl_token_2022_interface::ID);
                let state = StateWithExtensions::<Mint>::unpack(&mint.data)?;
                assert!(state.base.mint_authority.is_none());
                assert_eq!(
                    state.get_variable_len_extension::<TokenMetadata>()?.uri,
                    uri
                );
                spl_token_2022_interface::ID
            }
            NftStandard::TokenMetadata | NftStandard::ProgrammableTokenMetadata => {
                let metadata =
                    Metadata::from_bytes(&rpc.get_account_data(&Metadata::find_pda(&id).0)?)?;
                assert_eq!(metadata.uri.trim_end_matches('\0'), uri);
                let expected = if standard == NftStandard::ProgrammableTokenMetadata {
                    let ata = get_associated_token_address_with_program_id(
                        &recipient,
                        &id,
                        &spl_token_interface::ID,
                    );
                    TokenRecord::from_bytes(
                        &rpc.get_account_data(&TokenRecord::find_pda(&id, &ata).0)?,
                    )?;
                    TokenStandard::ProgrammableNonFungible
                } else {
                    TokenStandard::NonFungible
                };
                assert_eq!(metadata.token_standard, Some(expected));
                spl_token_interface::ID
            }
            NftStandard::Core => {
                let core = rpc.get_account(&id)?;
                assert_eq!(core.owner, mpl_core::ID);
                let asset = BaseAssetV1::from_bytes(&core.data)?;
                assert_eq!(asset.owner, recipient);
                assert_eq!(asset.uri, uri);
                continue;
            }
            NftStandard::BubblegumV2 { .. } => {
                assert_eq!(get_asset_id(&tree, nonce), id);
                nonce += 1;
                continue;
            }
        };
        let ata = get_associated_token_address_with_program_id(&recipient, &id, &program);
        let balance = rpc.get_token_account_balance(&ata)?;
        assert_eq!((balance.amount.as_str(), balance.decimals), ("1", 0));
        assert_eq!(rpc.get_token_supply(&id)?.amount, "1");
    }
    // A rejected mint must leave neither a leaf nor a paid metadata inscription.
    let unknown_tree = AccountAddress::new(Keypair::new().pubkey().to_bytes());
    let error = minter
        .mint(NftMintRequest {
            standard: NftStandard::BubblegumV2 {
                merkle_tree: unknown_tree,
            },
            recipient: AccountAddress::new(recipient.to_bytes()),
        })
        .unwrap_err();
    let MinterError::NftConfirmation { inscription, .. } = error else {
        panic!("expected failed issuance: {error}")
    };
    assert!(
        rpc.get_account_with_commitment(
            &Address::from(*inscription.value()),
            CommitmentConfig::confirmed()
        )?
        .value
        .is_none()
    );
    Ok(())
}
