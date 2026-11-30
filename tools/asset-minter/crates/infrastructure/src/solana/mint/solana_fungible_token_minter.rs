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
        let (instructions, token_account) = match request.program {
            TokenProgram::Token2022 => {
                let rent = self
                    .rpc
                    .get_minimum_balance_for_rent_exemption(Token2022MintInstructions::MINT_SPACE)
                    .map_err(MinterError::preparation)?;
                let plan = Token2022MintInstructions::new(
                    &payer,
                    &mint_address,
                    &Address::from(*request.recipient.value()),
                    request.amount,
                    rent,
                )?;
                (plan.instructions, plan.token_account)
            }
        };
        let blockhash = self
            .rpc
            .get_latest_blockhash()
            .map_err(MinterError::preparation)?;
        let mut transaction = Transaction::new_with_payer(&instructions, Some(&payer));
        transaction
            .try_sign(&[&self.payer, &mint], blockhash)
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
            signature: TransactionSignature::new(signature.into()),
        })
    }
}
