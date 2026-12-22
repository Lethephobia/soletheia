/// Public UTF-8 text carried by one Memo instruction.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct TransactionMemo {
    pub value: String,
}

impl TransactionMemo {
    pub fn value(&self) -> &str {
        &self.value
    }
}
