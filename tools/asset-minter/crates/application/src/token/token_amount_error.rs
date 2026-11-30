use thiserror::Error;

use super::TokenDecimals;

#[derive(Debug, Error, Eq, PartialEq)]
pub enum TokenAmountError {
    #[error("amount must be a decimal number, such as 1000 or 0.25")]
    InvalidFormat,

    #[error("amount is more precise than {decimals} decimal places")]
    ExcessPrecision { decimals: TokenDecimals },

    #[error("amount exceeds the maximum token supply of u64::MAX base units")]
    Overflow,

    #[error("amount must be greater than zero")]
    Zero,
}
