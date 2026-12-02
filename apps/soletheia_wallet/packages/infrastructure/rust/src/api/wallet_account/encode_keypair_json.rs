use crate::application::account::AccountAddress;
use crate::application::keypair::{Base58Keypair, KeypairJsonEncoder, KeypairJsonEncoderError};
use crate::infrastructure::solana::keypair::SolanaKeypairJsonEncoder;

#[flutter_rust_bridge::frb(sync)]
pub fn encode_keypair_json(
    address: AccountAddress,
    base58: String,
) -> Result<Vec<u8>, KeypairJsonEncoderError> {
    SolanaKeypairJsonEncoder.encode(address, &Base58Keypair::from_encoded(base58))
}
