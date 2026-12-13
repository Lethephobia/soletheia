use super::{ComputeUnits, TransactionByteSize};
use crate::application::token::Lamports;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct TransactionConfig {
    pub compute_unit_limit: ComputeUnits,
    pub loaded_accounts_data_size_limit: TransactionByteSize,
    pub heap_size: Option<TransactionByteSize>,
    pub priority_fee: Option<Lamports>,
}

impl TransactionConfig {
    pub const MAX_COMPUTE_UNIT_LIMIT: ComputeUnits = ComputeUnits::new(1_400_000);
    pub const MAX_LOADED_ACCOUNTS_DATA_SIZE_LIMIT: TransactionByteSize =
        TransactionByteSize::new(64 * 1024 * 1024);

    /// Use the full resource budget for the initial simulation.
    pub const fn for_simulation() -> Self {
        Self {
            compute_unit_limit: Self::MAX_COMPUTE_UNIT_LIMIT,
            loaded_accounts_data_size_limit: Self::MAX_LOADED_ACCOUNTS_DATA_SIZE_LIMIT,
            heap_size: None,
            priority_fee: None,
        }
    }
}
