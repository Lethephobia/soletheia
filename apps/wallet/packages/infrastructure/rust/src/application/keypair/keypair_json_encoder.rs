use super::{Base58Keypair, KeypairJsonEncoderError};
use crate::application::account::AccountAddress;

pub trait KeypairJsonEncoder {
    fn encode(
        &self,
        address: AccountAddress,
        keypair: &Base58Keypair,
    ) -> Result<Vec<u8>, KeypairJsonEncoderError>;
}
