use asset_minter_application::{
    account::AccountAddress, mint::MinterError, transaction::TransactionSignature,
};
use solana_instruction::Instruction;
use solana_keypair::Keypair;
use solana_packet::PACKET_DATA_SIZE;
use solana_rpc_client::rpc_client::RpcClient;
use solana_signer::Signer;
use solana_transaction::Transaction;

use crate::mpl_inscription::mint::{AssetFixture, InscriptionAccounts};

pub(super) struct InscribedMint;

impl InscribedMint {
    pub(super) fn prepare_and_upload_if_needed(
        rpc: &RpcClient,
        payer: &Keypair,
        asset: Option<&Keypair>,
        inscription: &Keypair,
        fixture: &AssetFixture,
        mint: Vec<Instruction>,
    ) -> Result<Transaction, MinterError> {
        let accounts = InscriptionAccounts::new(inscription.pubkey());
        let writes = accounts.instructions(payer.pubkey(), &fixture.json, &fixture.png)?;
        let mut instructions = Vec::from(writes);
        let split = instructions.len();
        instructions.extend(mint);
        let mut signers = vec![payer];
        signers.extend(asset);
        let blockhash = rpc
            .get_latest_blockhash()
            .map_err(MinterError::preparation)?;
        let tx = |ix: &[Instruction]| Transaction::new_with_payer(ix, Some(&payer.pubkey()));
        let mut combined = tx(&instructions);
        if Self::fits(&combined)? {
            signers.push(inscription);
            combined
                .try_sign(&signers, blockhash)
                .map_err(MinterError::preparation)?;
            return Ok(combined);
        }

        // Mint instructions only reference the URI. Check the mint before paying for a
        // separate inscription, including collection authority and Merkle tree checks.
        let mut issue = tx(&instructions[split..]);
        let mut upload = tx(&instructions[..split]);
        if !Self::fits(&issue)? || !Self::fits(&upload)? {
            return Err(MinterError::TransactionTooLarge);
        }
        issue
            .try_sign(&signers, blockhash)
            .map_err(MinterError::preparation)?;
        upload
            .try_sign(&[payer, inscription], blockhash)
            .map_err(MinterError::preparation)?;
        let simulation = rpc
            .simulate_transaction(&issue)
            .map_err(MinterError::preparation)?
            .value;
        let address = AccountAddress::new(accounts.data.to_bytes());
        if let Some(error) = simulation.err {
            return Err(MinterError::Simulation {
                inscription: address,
                reason: format!(
                    "{error}: {}",
                    simulation.logs.unwrap_or_default().join("; ")
                ),
            });
        }
        rpc.send_and_confirm_transaction(&upload)
            .map_err(|source| MinterError::InscriptionConfirmation {
                inscription: address,
                signature: TransactionSignature::new(upload.signatures[0].into()),
                source: Box::new(source),
            })?;
        Ok(issue)
    }

    fn fits(tx: &Transaction) -> Result<bool, MinterError> {
        Ok(
            wincode::serialized_size(tx).map_err(MinterError::preparation)?
                <= PACKET_DATA_SIZE as u64,
        )
    }
}
