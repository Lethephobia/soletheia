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
use solana_transaction::Transaction;

use crate::mpl_inscription::mint::{AssetFixture, InscriptionAccounts};
use crate::token_2022::mint::Token2022MintInstructions;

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
        let genesis = self
            .rpc
            .get_genesis_hash()
            .map_err(MinterError::preparation)?;
        let cluster = AssetFixture::cluster_name(&genesis.to_string());
        let fixture = AssetFixture::new(mint_address, &accounts, cluster)?;
        let mut instructions = accounts
            .instructions(payer, &fixture.json, &fixture.png)?
            .to_vec();
        let token_account = match request.program {
            TokenProgram::Token2022 => {
                let metadata = Token2022MintInstructions::metadata(mint_address, payer, &fixture);
                let space = Token2022MintInstructions::rent_space(&metadata)?;
                let rent = self
                    .rpc
                    .get_minimum_balance_for_rent_exemption(space)
                    .map_err(MinterError::preparation)?;
                let plan = Token2022MintInstructions::new(
                    &payer,
                    &metadata,
                    &Address::from(*request.recipient.value()),
                    request.amount,
                    rent,
                )?;
                instructions.extend(plan.instructions);
                plan.token_account
            }
        };
        let blockhash = self
            .rpc
            .get_latest_blockhash()
            .map_err(MinterError::preparation)?;
        let mut transaction = Transaction::new_with_payer(&instructions, Some(&payer));
        transaction
            .try_sign(&[&self.payer, &mint, &inscription], blockhash)
            .map_err(MinterError::preparation)?;

        let mint = MintAccountAddress::new(AccountAddress::new(mint_address.to_bytes()));
        let signature = self
            .rpc
            .send_and_confirm_transaction(&transaction)
            .map_err(|source| MinterError::Confirmation {
                mint,
                signature: TransactionSignature::new(transaction.signatures[0].into()),
                source: Box::new(source),
            })?;
        Ok(MintedFungibleToken {
            mint,
            token_account,
            metadata_inscription: AccountAddress::new(accounts.data.to_bytes()),
            signature: TransactionSignature::new(signature.into()),
        })
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use asset_minter_application::token::{TokenAmount, TokenDecimals};
    use solana_packet::PACKET_DATA_SIZE;

    #[test]
    fn metadata_logo_and_mint_fit_one_transaction_with_a_separate_recipient() {
        let payer = Address::from([77; 32]);
        let accounts = InscriptionAccounts::new(Address::from([233; 32]));
        for seed in 8..16 {
            let mint = Address::from([seed; 32]);
            let fixture = AssetFixture::new(mint, &accounts, "localnet").unwrap();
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
