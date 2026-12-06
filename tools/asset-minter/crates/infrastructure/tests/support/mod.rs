use solana_commitment_config::CommitmentConfig;
use solana_keypair::Keypair;
use solana_rpc_client::rpc_client::RpcClient;
use solana_signer::Signer;
use std::{error::Error, thread, time::Duration};

pub fn funded_validator() -> Result<(String, RpcClient, Keypair), Box<dyn Error>> {
    let port: u16 = std::env::var("ASSET_MINTER_TEST_RPC_PORT")
        .unwrap_or_else(|_| "8899".into())
        .parse()?;
    let url = format!("http://127.0.0.1:{port}");
    let rpc = RpcClient::new_with_commitment(url.clone(), CommitmentConfig::confirmed());
    let payer = Keypair::new();
    let airdrop = rpc.request_airdrop(&payer.pubkey(), 1_000_000_000)?;
    for _ in 0..40 {
        if rpc.confirm_transaction(&airdrop)? {
            return Ok((url, rpc, payer));
        }
        thread::sleep(Duration::from_millis(250));
    }
    Err("local test airdrop not confirmed".into())
}
