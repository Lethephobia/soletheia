use super::inscribed_mint::InscribedMint;
use asset_minter_application::{
    account::AccountAddress,
    fungible::{FungibleTokenMintRequest, MintedFungibleToken},
    mint::{Minter, MinterError},
    token::{MintAccountAddress, TokenProgram},
    transaction::TransactionSignature,
};
use solana_address::Address;
use solana_commitment_config::CommitmentConfig;
use solana_keypair::Keypair;
use solana_rpc_client::rpc_client::RpcClient;
use solana_signer::Signer;

use crate::mpl_inscription::mint::{AssetFixture, InscriptionAccounts};
use crate::token_2022::mint::{Token2022MintExtensions, Token2022MintInstructions};

pub struct SolanaFungibleTokenMinter {
    rpc: RpcClient,
    payer: Keypair,
}

impl SolanaFungibleTokenMinter {
    pub fn new(rpc_url: String, payer: Keypair) -> Self {
        Self {
            rpc: RpcClient::new_with_commitment(rpc_url, CommitmentConfig::confirmed()),
            payer,
        }
    }
}

impl Minter for SolanaFungibleTokenMinter {
    type Request = FungibleTokenMintRequest;
    type Output = MintedFungibleToken;

    fn mint(&self, request: Self::Request) -> Result<Self::Output, MinterError> {
        let mint = Keypair::new();
        let payer = self.payer.pubkey();
        let mint_address = mint.pubkey();
        let inscription = Keypair::new();
        let accounts = InscriptionAccounts::new(inscription.pubkey());
        let extensions = Token2022MintExtensions::new(&payer, &mint_address, &request.extensions)?;
        let genesis = self
            .rpc
            .get_genesis_hash()
            .map_err(MinterError::preparation)?;
        let cluster = AssetFixture::cluster_name(&genesis.to_string());
        let fixture = AssetFixture::fungible(mint_address, &accounts, cluster)?;
        let plan = match request.program {
            TokenProgram::Token2022 => {
                let metadata = Token2022MintInstructions::metadata(mint_address, payer, &fixture);
                let space = extensions.rent_space(&metadata)?;
                let rent = self
                    .rpc
                    .get_minimum_balance_for_rent_exemption(space)
                    .map_err(MinterError::preparation)?;
                Token2022MintInstructions::new(
                    &payer,
                    &metadata,
                    &Address::from(*request.recipient.value()),
                    request.amount,
                    rent,
                    extensions,
                )?
            }
        };
        let transaction = InscribedMint::prepare_and_upload_if_needed(
            &self.rpc,
            &self.payer,
            Some(&mint),
            &inscription,
            &fixture,
            plan.instructions,
        )?;
        let inscription = AccountAddress::new(accounts.data.to_bytes());
        let mint = MintAccountAddress::new(AccountAddress::new(mint_address.to_bytes()));
        let signature = self
            .rpc
            .send_and_confirm_transaction(&transaction)
            .map_err(|source| MinterError::Confirmation {
                mint,
                inscription,
                signature: Box::new(TransactionSignature::new(transaction.signatures[0].into())),
                source: Box::new(source),
            })?;
        Ok(MintedFungibleToken {
            mint,
            token_account: plan.token_account,
            metadata_inscription: inscription,
            signature: TransactionSignature::new(signature.into()),
        })
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use asset_minter_application::token::{TokenAmount, TokenDecimals};
    use solana_packet::PACKET_DATA_SIZE;
    use solana_transaction::Transaction;

    #[test]
    fn metadata_logo_and_mint_fit_one_transaction_with_a_separate_recipient() {
        let payer = Address::from([77; 32]);
        let accounts = InscriptionAccounts::new(Address::from([233; 32]));
        for seed in 8..16 {
            let mint = Address::from([seed; 32]);
            let fixture = AssetFixture::fungible(mint, &accounts, "localnet").unwrap();
            let metadata = Token2022MintInstructions::metadata(mint, payer, &fixture);
            let mut instructions = accounts
                .instructions(payer, &fixture.json, &fixture.png)
                .unwrap()
                .to_vec();
            let amount = TokenAmount::from_ui_amount("12.345", TokenDecimals::new(6)).unwrap();
            let plan = Token2022MintInstructions::new(
                &payer,
                &metadata,
                &Address::from([22; 32]),
                amount,
                100,
                Token2022MintExtensions::new(&payer, &mint, &[]).unwrap(),
            )
            .unwrap();
            instructions.extend(plan.instructions);
            let tx = Transaction::new_with_payer(&instructions, Some(&payer));
            let size = wincode::serialized_size(&tx).unwrap();
            assert_eq!(tx.signatures.len(), 3);
            assert!(
                size <= PACKET_DATA_SIZE as u64,
                "transaction is {size} bytes"
            );
        }
    }
}
