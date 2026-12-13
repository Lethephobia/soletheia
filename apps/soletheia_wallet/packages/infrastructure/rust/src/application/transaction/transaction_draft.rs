use super::InstructionDraft;
use crate::application::account::AccountAddress;

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct TransactionDraft {
    pub fee_payer: AccountAddress,
    pub instructions: Vec<InstructionDraft>,
}
