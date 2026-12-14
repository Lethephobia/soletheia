use super::{
    Blockhash, TransactionBuilderError, TransactionConfig, TransactionDraft, UnsignedTransaction,
};

pub trait TransactionBuilder {
    fn build(
        &self,
        draft: &TransactionDraft,
        recent_blockhash: Blockhash,
        config: TransactionConfig,
    ) -> Result<UnsignedTransaction, TransactionBuilderError>;
}
