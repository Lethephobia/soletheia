use std::error::Error;

use thiserror::Error;

use crate::{
    account::AccountAddress, token::MintAccountAddress, transaction::TransactionSignature,
};

#[derive(Debug, Error)]
pub enum MinterError {
    #[error("could not prepare the mint transaction: {0}")]
    Preparation(#[source] Box<dyn Error + Send + Sync>),

    #[error("the mint or inscription exceeds the Solana transaction size limit")]
    TransactionTooLarge,

    #[error("Token-2022 metadata extension NFTs do not support Metaplex collections")]
    UnsupportedCollection,

    #[error("mint simulation failed before writing inscription {inscription}: {reason}")]
    Simulation {
        inscription: AccountAddress,
        reason: String,
    },

    #[error("could not confirm inscription {inscription} (transaction {signature}): {source}")]
    InscriptionConfirmation {
        inscription: AccountAddress,
        signature: TransactionSignature,
        #[source]
        source: Box<dyn Error + Send + Sync>,
    },

    #[error("collection {collection} was created, but minting the member failed: {source}")]
    CollectionMember {
        collection: AccountAddress,
        #[source]
        source: Box<MinterError>,
    },

    #[error(
        "could not confirm mint {mint} (transaction {signature}, inscription {inscription}): {source}"
    )]
    Confirmation {
        mint: MintAccountAddress,
        inscription: AccountAddress,
        signature: Box<TransactionSignature>,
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
