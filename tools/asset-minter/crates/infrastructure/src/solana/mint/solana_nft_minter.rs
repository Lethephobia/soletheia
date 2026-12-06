use asset_minter_application::{
    account::AccountAddress,
    mint::{Minter, MinterError},
    nft::{MintedNft, NftAssetId, NftCollection, NftCollectionName, NftMintRequest, NftStandard},
    transaction::TransactionSignature,
};
use mpl_token_metadata::types::TokenStandard;
use solana_address::Address;
use solana_commitment_config::CommitmentConfig;
use solana_instruction::Instruction;
use solana_keypair::Keypair;
use solana_rpc_client::rpc_client::RpcClient;
use solana_rpc_client_types::config::RpcTransactionConfig;
use solana_signer::Signer;
use solana_transaction::Transaction;
use solana_transaction_status_client_types::UiTransactionEncoding;

use super::inscribed_mint::InscribedMint;
use crate::{
    mpl_bubblegum::nft::BubblegumNftInstructions,
    mpl_core::nft::CoreNftInstructions,
    mpl_inscription::mint::{AssetFixture, InscriptionAccounts},
    mpl_token_metadata::nft::TokenMetadataNftInstructions,
    token_2022::mint::{Token2022MintExtensions, Token2022MintInstructions},
};

pub struct SolanaNftMinter {
    rpc: RpcClient,
    payer: Keypair,
}

impl SolanaNftMinter {
    pub fn new(rpc_url: String, payer: Keypair) -> Self {
        Self {
            rpc: RpcClient::new_with_commitment(rpc_url, CommitmentConfig::confirmed()),
            payer,
        }
    }

    fn instructions(
        &self,
        standard: NftStandard,
        recipient: Address,
        collection: Option<Address>,
        asset: Address,
        fixture: &AssetFixture,
    ) -> Result<Vec<Instruction>, MinterError> {
        let payer = self.payer.pubkey();
        Ok(match standard {
            NftStandard::Token2022 => {
                let metadata = Token2022MintInstructions::metadata(asset, payer, fixture);
                let extensions = Token2022MintExtensions::new(&payer, &asset, &[])?;
                let space = extensions.rent_space(&metadata)?;
                let rent = self
                    .rpc
                    .get_minimum_balance_for_rent_exemption(space)
                    .map_err(MinterError::preparation)?;
                Token2022MintInstructions::nft(&payer, &metadata, &recipient, rent, extensions)?
            }
            NftStandard::TokenMetadata => TokenMetadataNftInstructions::mint(
                payer,
                recipient,
                asset,
                fixture,
                TokenStandard::NonFungible,
                collection,
            ),
            NftStandard::ProgrammableTokenMetadata => TokenMetadataNftInstructions::mint(
                payer,
                recipient,
                asset,
                fixture,
                TokenStandard::ProgrammableNonFungible,
                collection,
            ),
            NftStandard::Core => vec![CoreNftInstructions::mint(
                payer, recipient, asset, fixture, collection,
            )],
            NftStandard::BubblegumV2 { merkle_tree } => vec![BubblegumNftInstructions::mint(
                payer,
                recipient,
                Address::from(*merkle_tree.value()),
                fixture,
                collection,
            )],
        })
    }

    fn confirmed_leaf(
        &self,
        tx: &Transaction,
        tree: Address,
        recipient: Address,
    ) -> Result<Address, Box<dyn std::error::Error + Send + Sync>> {
        let config = RpcTransactionConfig {
            encoding: Some(UiTransactionEncoding::Json),
            commitment: Some(CommitmentConfig::confirmed()),
            ..Default::default()
        };
        // A confirmed signature can precede availability in the RPC transaction history.
        let fetch = || {
            self.rpc
                .get_transaction_with_config(&tx.signatures[0], config)
        };
        let mut receipt = fetch();
        for _ in 0..4 {
            if receipt.is_ok() {
                break;
            }
            std::thread::sleep(std::time::Duration::from_millis(500));
            receipt = fetch();
        }
        let inner = receipt?
            .transaction
            .meta
            .ok_or("RPC did not return transaction metadata")?
            .inner_instructions
            .ok_or("RPC did not return inner instructions")?;
        BubblegumNftInstructions::minted_leaf(&tx.message.account_keys, &inner, tree, recipient)
            .ok_or_else(|| "mint transaction contains no matching Bubblegum V2 leaf".into())
    }

    fn create_collection(
        &self,
        standard: NftStandard,
        name: &NftCollectionName,
        cluster: &str,
    ) -> Result<AccountAddress, MinterError> {
        let payer = self.payer.pubkey();
        let collection = Keypair::new();
        let address = collection.pubkey();
        let inscription = Keypair::new();
        let accounts = InscriptionAccounts::new(inscription.pubkey());
        let fixture = AssetFixture::collection(address, &accounts, cluster, name)?;
        let instructions = match standard {
            NftStandard::Token2022 => return Err(MinterError::UnsupportedCollection),
            NftStandard::TokenMetadata | NftStandard::ProgrammableTokenMetadata => {
                TokenMetadataNftInstructions::collection(payer, address, &fixture)
            }
            NftStandard::Core | NftStandard::BubblegumV2 { .. } => {
                vec![CoreNftInstructions::collection(payer, address, &fixture)]
            }
        };
        self.issue(Some(&collection), &inscription, &fixture, instructions)?;
        Ok(AccountAddress::new(address.to_bytes()))
    }

    fn issue(
        &self,
        asset: Option<&Keypair>,
        inscription: &Keypair,
        fixture: &AssetFixture,
        instructions: Vec<Instruction>,
    ) -> Result<Transaction, MinterError> {
        let tx = InscribedMint::prepare_and_upload_if_needed(
            &self.rpc,
            &self.payer,
            asset,
            inscription,
            fixture,
            instructions,
        )?;
        self.rpc
            .send_and_confirm_transaction(&tx)
            .map_err(|source| MinterError::NftConfirmation {
                signature: TransactionSignature::new(tx.signatures[0].into()),
                inscription: AccountAddress::new(inscription.pubkey().to_bytes()),
                source: Box::new(source),
            })?;
        Ok(tx)
    }

    fn mint_asset(
        &self,
        standard: NftStandard,
        recipient: AccountAddress,
        collection: Option<AccountAddress>,
        cluster: &str,
    ) -> Result<MintedNft, MinterError> {
        let recipient = Address::from(*recipient.value());
        let inscription = Keypair::new();
        let accounts = InscriptionAccounts::new(inscription.pubkey());
        // A compressed asset is identified by its leaf and has no mint or asset signer.
        let asset = match standard {
            NftStandard::BubblegumV2 { .. } => None,
            _ => Some(Keypair::new()),
        };
        let fixture_address = asset.as_ref().map(Signer::pubkey).unwrap_or(accounts.data);
        let fixture = AssetFixture::nft(fixture_address, &accounts, cluster)?;
        let instructions = self.instructions(
            standard,
            recipient,
            collection.map(|id| Address::from(*id.value())),
            fixture_address,
            &fixture,
        )?;
        let tx = self.issue(asset.as_ref(), &inscription, &fixture, instructions)?;
        let signature = TransactionSignature::new(tx.signatures[0].into());
        let inscription = AccountAddress::new(accounts.data.to_bytes());
        let id = match standard {
            NftStandard::BubblegumV2 { merkle_tree } => self
                .confirmed_leaf(&tx, Address::from(*merkle_tree.value()), recipient)
                .map_err(|source| MinterError::NftReceipt {
                    signature,
                    inscription,
                    source,
                })?,
            _ => fixture_address,
        };
        Ok(MintedNft {
            asset_id: NftAssetId::new(AccountAddress::new(id.to_bytes())),
            metadata_inscription: inscription,
            collection,
            signature,
        })
    }
}

impl Minter for SolanaNftMinter {
    type Request = NftMintRequest;
    type Output = MintedNft;

    fn mint(&self, request: NftMintRequest) -> Result<MintedNft, MinterError> {
        if request.standard == NftStandard::Token2022 && request.collection.is_some() {
            return Err(MinterError::UnsupportedCollection);
        }
        let genesis = self
            .rpc
            .get_genesis_hash()
            .map_err(MinterError::preparation)?;
        let cluster = AssetFixture::cluster_name(&genesis.to_string());
        let collection = match request.collection {
            Some(NftCollection::Create(name)) => {
                let collection = self.create_collection(request.standard, &name, cluster)?;
                return self
                    .mint_asset(
                        request.standard,
                        request.recipient,
                        Some(collection),
                        cluster,
                    )
                    .map_err(|source| MinterError::CollectionMember {
                        collection,
                        source: Box::new(source),
                    });
            }
            Some(NftCollection::Existing(address)) => Some(address),
            None => None,
        };
        self.mint_asset(request.standard, request.recipient, collection, cluster)
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use solana_packet::PACKET_DATA_SIZE;

    #[test]
    fn rejects_metaplex_collections_for_extension_only_nfts_before_any_rpc() {
        let minter = SolanaNftMinter {
            payer: Keypair::new(),
            rpc: RpcClient::new_mock("fails"),
        };
        let result = minter.mint(NftMintRequest {
            standard: NftStandard::Token2022,
            recipient: AccountAddress::new([42; 32]),
            collection: Some(NftCollection::Create("First Light".parse().unwrap())),
        });
        assert!(matches!(result, Err(MinterError::UnsupportedCollection)));
    }

    #[test]
    fn each_standard_fits_a_mint_transaction_with_a_separate_recipient() {
        let minter = SolanaNftMinter {
            payer: Keypair::new(),
            rpc: RpcClient::new_mock("succeeds"),
        };
        let payer = minter.payer.pubkey();
        let recipient = Address::from([150; 32]);
        let accounts = InscriptionAccounts::new(Address::from([220; 32]));
        let standards = [
            NftStandard::Token2022,
            NftStandard::TokenMetadata,
            NftStandard::ProgrammableTokenMetadata,
            NftStandard::Core,
            NftStandard::BubblegumV2 {
                merkle_tree: AccountAddress::new([44; 32]),
            },
        ];
        for seed in 8..16 {
            let asset = Address::from([seed; 32]);
            let fixture = AssetFixture::nft(asset, &accounts, "localnet").unwrap();
            let upload = accounts
                .instructions(payer, &fixture.json, &fixture.png)
                .unwrap();
            let tx = Transaction::new_with_payer(&upload, Some(&payer));
            assert!(wincode::serialized_size(&tx).unwrap() <= PACKET_DATA_SIZE as u64);
            for standard in standards {
                let collection =
                    (standard != NftStandard::Token2022).then(|| Address::from([84; 32]));
                let instructions = minter
                    .instructions(standard, recipient, collection, asset, &fixture)
                    .unwrap();
                let tx = Transaction::new_with_payer(&instructions, Some(&payer));
                let size = wincode::serialized_size(&tx).unwrap();
                assert!(
                    size <= PACKET_DATA_SIZE as u64,
                    "{standard:?} transaction is {size} bytes"
                );
                assert_eq!(
                    tx.signatures.len(),
                    if matches!(standard, NftStandard::BubblegumV2 { .. }) {
                        1
                    } else {
                        2
                    }
                );
            }
        }
    }
}
