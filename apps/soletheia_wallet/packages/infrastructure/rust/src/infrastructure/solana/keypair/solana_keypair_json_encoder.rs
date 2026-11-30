use crate::application::account::AccountAddress;
use crate::application::keypair::{Base58Keypair, KeypairJsonEncoder, KeypairJsonEncoderError};
use solana_keypair::{write_keypair, Keypair, Signer};

pub struct SolanaKeypairJsonEncoder;

impl KeypairJsonEncoder for SolanaKeypairJsonEncoder {
    fn encode(
        &self,
        address: AccountAddress,
        keypair: &Base58Keypair,
    ) -> Result<Vec<u8>, KeypairJsonEncoderError> {
        let keypair = Keypair::try_from_base58_string(keypair.value())
            .map_err(|_| KeypairJsonEncoderError::InvalidKeypair)?;
        if keypair.pubkey().as_ref() != address.value() {
            return Err(KeypairJsonEncoderError::AddressMismatch);
        }
        write_keypair(&keypair, &mut std::io::sink())
            .map(String::into_bytes)
            .map_err(|_| KeypairJsonEncoderError::EncodingFailed)
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::application::keypair::KeypairParser;
    use crate::infrastructure::solana::keypair::SolanaKeypairParser;

    #[test]
    fn encodes_a_cli_keypair_that_round_trips_through_wallet_import() {
        let key = Keypair::new();
        let address = AccountAddress::new(key.pubkey().to_bytes());
        let encoded = Base58Keypair::from_encoded(key.to_base58_string());
        let json = SolanaKeypairJsonEncoder.encode(address, &encoded).unwrap();
        let restored = solana_keypair::read_keypair(&mut json.as_slice()).unwrap();
        assert_eq!(restored.pubkey(), key.pubkey());
        let imported = SolanaKeypairParser
            .parse(std::str::from_utf8(&json).unwrap())
            .unwrap();
        assert_eq!(imported.address(), address);
        assert!(imported.private_key().value() == key.secret_bytes());
    }

    #[test]
    fn rejects_invalid_keys_and_mismatched_filenames() {
        let key = Keypair::new();
        let address = AccountAddress::new([0; 32]);
        let invalid = Base58Keypair::from_encoded("invalid".to_owned());
        let encoded = Base58Keypair::from_encoded(key.to_base58_string());
        assert!(matches!(
            SolanaKeypairJsonEncoder.encode(address, &invalid),
            Err(KeypairJsonEncoderError::InvalidKeypair)
        ));
        assert!(matches!(
            SolanaKeypairJsonEncoder.encode(address, &encoded),
            Err(KeypairJsonEncoderError::AddressMismatch)
        ));
    }
}
