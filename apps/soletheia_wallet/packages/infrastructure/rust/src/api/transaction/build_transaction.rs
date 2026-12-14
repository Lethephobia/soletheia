use crate::application::transaction::{
    Blockhash, SignableTransaction, TransactionBuilder, TransactionBuilderError, TransactionConfig,
    TransactionDraft,
};
use crate::infrastructure::solana::transaction::SolanaTransactionBuilder;

pub fn build_transaction(
    draft: TransactionDraft,
    recent_blockhash: Blockhash,
    config: TransactionConfig,
) -> Result<SignableTransaction, TransactionBuilderError> {
    SolanaTransactionBuilder.build(&draft, recent_blockhash, config)
}
