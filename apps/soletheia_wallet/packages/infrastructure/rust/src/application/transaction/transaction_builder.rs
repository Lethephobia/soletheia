use super::{
    RecentBlockhash, TransactionBuilderError, TransactionConfig, TransactionDraft,
    UnsignedTransaction,
};

pub trait TransactionBuilder {
    fn build(
        &self,
        draft: &TransactionDraft,
        recent_blockhash: RecentBlockhash,
        config: TransactionConfig,
    ) -> Result<UnsignedTransaction, TransactionBuilderError>;
}
