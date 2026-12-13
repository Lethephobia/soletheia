use crate::application::transaction::{
    RecentBlockhash, TransactionBuilder, TransactionBuilderError, TransactionConfig,
    TransactionDraft, UnsignedTransaction,
};
use crate::infrastructure::solana::transaction::SolanaTransactionBuilder;

pub fn build_transaction(
    draft: TransactionDraft,
    recent_blockhash: RecentBlockhash,
    config: TransactionConfig,
) -> Result<UnsignedTransaction, TransactionBuilderError> {
    SolanaTransactionBuilder.build(&draft, recent_blockhash, config)
}
