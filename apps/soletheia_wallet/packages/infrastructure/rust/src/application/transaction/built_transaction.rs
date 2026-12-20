use super::{SignableTransaction, TransactionAccount};

/// Account keys are in the same order as the balances returned by simulation.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct BuiltTransaction {
    pub transaction: SignableTransaction,
    pub accounts: Vec<TransactionAccount>,
}
