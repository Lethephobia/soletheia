use super::{
    Blockhash, SignableTransaction, TransactionBuilderError, TransactionConfig, TransactionDraft,
};

pub trait TransactionBuilder {
    fn build(
        &self,
        draft: &TransactionDraft,
        recent_blockhash: Blockhash,
        config: TransactionConfig,
    ) -> Result<SignableTransaction, TransactionBuilderError>;
}
