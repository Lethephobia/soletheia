use super::{SignableTransaction, SignedTransaction};

#[derive(Clone, Debug, PartialEq, Eq)]
pub enum TransactionSigningResult {
    Signable(SignableTransaction),
    Signed(SignedTransaction),
}
