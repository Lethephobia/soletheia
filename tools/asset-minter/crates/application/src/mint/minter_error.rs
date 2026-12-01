use std::error::Error;

use thiserror::Error;

use crate::{
    account::AccountAddress, token::MintAccountAddress, transaction::TransactionSignature,
};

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
    #[error(
        "could not confirm NFT issuance (transaction {signature}, inscription {inscription}): {source}"
    )]
    NftConfirmation {
        signature: TransactionSignature,
        inscription: AccountAddress,
        #[source]
        source: Box<dyn Error + Send + Sync>,
    },

    #[error(
        "NFT issuance is confirmed (transaction {signature}, inscription {inscription}), but the compressed asset ID could not be read: {source}"
    )]
    NftReceipt {
        signature: TransactionSignature,
        inscription: AccountAddress,
        #[source]
        source: Box<dyn Error + Send + Sync>,
    },
}

impl MinterError {
    pub fn preparation(source: impl Error + Send + Sync + 'static) -> Self {
        Self::Preparation(Box::new(source))
    }
}
