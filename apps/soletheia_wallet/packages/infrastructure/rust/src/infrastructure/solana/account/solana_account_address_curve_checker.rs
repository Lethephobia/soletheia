use crate::application::account::{AccountAddress, AccountAddressCurveChecker};
use solana_address::Address;

pub struct SolanaAccountAddressCurveChecker;

impl AccountAddressCurveChecker for SolanaAccountAddressCurveChecker {
    fn is_on_curve(&self, address: AccountAddress) -> bool {
        Address::from(*address.value()).is_on_curve()
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use solana_keypair::{Keypair, Signer};

    #[test]
    fn distinguishes_a_public_key_from_an_associated_token_address() {
        let checker = SolanaAccountAddressCurveChecker;
        let wallet = Keypair::new_from_array([1; 32]).pubkey();
        let ata = Address::from_str_const("aqxoAhCwpy3oB1BpNw9hL1HdLYLgPpbPjzxDrrQj3Fs");
        assert!(checker.is_on_curve(AccountAddress::new(wallet.to_bytes())));
        assert!(!checker.is_on_curve(AccountAddress::new(ata.to_bytes())));
    }
}
