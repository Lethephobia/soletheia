use std::error::Error;

#[derive(Debug, thiserror::Error)]
#[flutter_rust_bridge::frb(non_opaque)]
pub enum TransactionBuilderError {
    #[error("a transaction requires at least one instruction")]
    NoInstructions,

    #[error("compute unit limit is outside the supported range")]
    InvalidComputeUnitLimit,

    #[error("loaded accounts data size limit is outside the supported range")]
    InvalidLoadedAccountsDataSizeLimit,

    #[error("could not build the transaction")]
    BuildFailed(#[source] Box<dyn Error + Send + Sync>),

    #[error("transaction size {size} exceeds the maximum of {maximum} bytes")]
    TransactionTooLarge { size: usize, maximum: usize },
}
