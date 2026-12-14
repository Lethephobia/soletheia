use super::{SignableTransaction, TransactionSignerError, TransactionSigningResult};
use crate::application::account::AccountAddress;

pub trait TransactionSigner {
    /// Adds signatures for a nonempty subset of the remaining required signers.
    /// Existing signatures must verify against the original message.
    fn sign(
        &self,
        transaction: &SignableTransaction,
        signers: &[AccountAddress],
    ) -> Result<TransactionSigningResult, TransactionSignerError>;
}
