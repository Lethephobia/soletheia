use crate::application::account::AccountAddress;

/// Account privileges in the compiled transaction message.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct TransactionAccount {
    pub pubkey: AccountAddress,
    pub signer: bool,
    pub writable: bool,
}
