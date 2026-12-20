use crate::application::account::{AccountAddress, AccountAddressCurveChecker};
use crate::infrastructure::solana::account::SolanaAccountAddressCurveChecker;

#[flutter_rust_bridge::frb(sync)]
pub fn is_account_address_on_curve(address: AccountAddress) -> bool {
    SolanaAccountAddressCurveChecker.is_on_curve(address)
}
