use std::error::Error;

use thiserror::Error;

use crate::{token::MintAccountAddress, transaction::TransactionSignature};

#[derive(Debug, Error)]
pub enum MinterError {
    #[error("could not prepare the mint transaction: {0}")]
    Preparation(#[source] Box<dyn Error + Send + Sync>),

    #[error("could not confirm mint {mint} (transaction {signature}): {source}")]
    Confirmation {
        mint: MintAccountAddress,
        signature: TransactionSignature,
        #[source]
        source: Box<dyn Error + Send + Sync>,
    },
}

impl MinterError {
    pub fn preparation(source: impl Error + Send + Sync + 'static) -> Self {
        Self::Preparation(Box::new(source))
    }
}
