use crate::application::transaction::{
    Blockhash, TransactionBuilder, TransactionBuilderError, TransactionConfig, TransactionDraft,
    UnsignedTransaction,
};
use crate::infrastructure::solana::transaction::SolanaTransactionBuilder;

pub fn build_transaction(
    draft: TransactionDraft,
    recent_blockhash: Blockhash,
    config: TransactionConfig,
) -> Result<UnsignedTransaction, TransactionBuilderError> {
    SolanaTransactionBuilder.build(&draft, recent_blockhash, config)
}
