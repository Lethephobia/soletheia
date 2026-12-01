use asset_minter_application::{
    account::AccountAddress,
    mint::{Minter, MinterError},
    nft::{MintedNft, NftAssetId, NftMintRequest, NftStandard},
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

use crate::{
    mpl_bubblegum::nft::BubblegumNftInstructions,
    mpl_core::nft::CoreNftInstructions,
    mpl_inscription::mint::{AssetFixture, InscriptionAccounts},
    mpl_token_metadata::nft::TokenMetadataNftInstructions,
    token_2022::mint::Token2022MintInstructions,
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
        request: NftMintRequest,
        asset: Address,
        fixture: &AssetFixture,
    ) -> Result<Vec<Instruction>, MinterError> {
        let payer = self.payer.pubkey();
        let recipient = Address::from(*request.recipient.value());
        Ok(match request.standard {
            NftStandard::Token2022 => {
                let metadata = Token2022MintInstructions::metadata(asset, payer, fixture);
                let space = Token2022MintInstructions::rent_space(&metadata)?;
                let rent = self
                    .rpc
                    .get_minimum_balance_for_rent_exemption(space)
                    .map_err(MinterError::preparation)?;
                Token2022MintInstructions::nft(&payer, &metadata, &recipient, rent)?
            }
            NftStandard::TokenMetadata => TokenMetadataNftInstructions::mint(
                payer,
                recipient,
                asset,
                fixture,
                TokenStandard::NonFungible,
            ),
            NftStandard::ProgrammableTokenMetadata => TokenMetadataNftInstructions::mint(
                payer,
                recipient,
                asset,
                fixture,
                TokenStandard::ProgrammableNonFungible,
            ),
            NftStandard::Core => vec![CoreNftInstructions::mint(payer, recipient, asset, fixture)],
            NftStandard::BubblegumV2 { merkle_tree } => vec![BubblegumNftInstructions::mint(
                payer,
                recipient,
                Address::from(*merkle_tree.value()),
                fixture,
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
}

impl Minter for SolanaNftMinter {
    type Request = NftMintRequest;
    type Output = MintedNft;

    fn mint(&self, request: NftMintRequest) -> Result<MintedNft, MinterError> {
        let payer = self.payer.pubkey();
        let recipient = Address::from(*request.recipient.value());
        let inscription = Keypair::new();
        let accounts = InscriptionAccounts::new(inscription.pubkey());
        // A compressed asset is identified by its leaf and has no mint or asset signer.
        let asset = match request.standard {
            NftStandard::BubblegumV2 { .. } => None,
            _ => Some(Keypair::new()),
        };
        let fixture_address = asset.as_ref().map(Signer::pubkey).unwrap_or(accounts.data);
        let genesis = self
            .rpc
            .get_genesis_hash()
            .map_err(MinterError::preparation)?;
        let fixture = AssetFixture::new(
            fixture_address,
            &accounts,
            AssetFixture::cluster_name(&genesis.to_string()),
        )?;
        let mut instructions = accounts
            .instructions(payer, &fixture.json, &fixture.png)?
            .to_vec();
        instructions.extend(self.instructions(request, fixture_address, &fixture)?);
        let blockhash = self
            .rpc
            .get_latest_blockhash()
            .map_err(MinterError::preparation)?;
        let mut tx = Transaction::new_with_payer(&instructions, Some(&payer));
        let mut signers = vec![&self.payer, &inscription];
        signers.extend(asset.as_ref());
        tx.try_sign(&signers, blockhash)
            .map_err(MinterError::preparation)?;
        let signature = TransactionSignature::new(tx.signatures[0].into());
        let inscription = AccountAddress::new(accounts.data.to_bytes());
        self.rpc
            .send_and_confirm_transaction(&tx)
            .map_err(|source| MinterError::NftConfirmation {
                signature,
                inscription,
                source: Box::new(source),
            })?;
        let id = match request.standard {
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
            signature,
        })
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use solana_packet::PACKET_DATA_SIZE;

    #[test]
    fn each_standard_fits_an_atomic_transaction_with_inscriptions_and_a_separate_recipient() {
        let minter = SolanaNftMinter {
            payer: Keypair::new(),
            rpc: RpcClient::new_mock("succeeds"),
        };
        let payer = minter.payer.pubkey();
        let recipient = AccountAddress::new([150; 32]);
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
            let fixture = AssetFixture::new(asset, &accounts, "localnet").unwrap();
            for standard in standards {
                let request = NftMintRequest {
                    standard,
                    recipient,
                };
                let mut instructions = accounts
                    .instructions(payer, &fixture.json, &fixture.png)
                    .unwrap()
                    .to_vec();
                instructions.extend(minter.instructions(request, asset, &fixture).unwrap());
                let tx = Transaction::new_with_payer(&instructions, Some(&payer));
                let size = wincode::serialized_size(&tx).unwrap();
                assert!(
                    size <= PACKET_DATA_SIZE as u64,
                    "{standard:?} transaction is {size} bytes"
                );
                assert_eq!(
                    tx.signatures.len(),
                    if matches!(standard, NftStandard::BubblegumV2 { .. }) {
                        2
                    } else {
                        3
                    }
                );
            }
        }
    }
}
