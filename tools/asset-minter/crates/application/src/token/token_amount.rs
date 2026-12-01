use super::{TokenAmountError, TokenDecimals};

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct TokenAmount {
    base_units: u64,
    decimals: TokenDecimals,
}

impl TokenAmount {
    pub const ONE_INDIVISIBLE: Self = Self {
        base_units: 1,
        decimals: TokenDecimals::new(0),
    };

    pub fn from_ui_amount(text: &str, decimals: TokenDecimals) -> Result<Self, TokenAmountError> {
        let (whole, fraction) = text.split_once('.').unwrap_or((text, ""));
        if whole.is_empty()
            || text.ends_with('.')
            || !whole
                .bytes()
                .chain(fraction.bytes())
                .all(|b| b.is_ascii_digit())
        {
            return Err(TokenAmountError::InvalidFormat);
        }

        let fraction = fraction.trim_end_matches('0');
        let padding = usize::from(decimals.value())
            .checked_sub(fraction.len())
            .ok_or(TokenAmountError::ExcessPrecision { decimals })?;
        let mut digits = whole
            .bytes()
            .chain(fraction.bytes())
            .chain(std::iter::repeat_n(b'0', padding));
        let base_units = digits.try_fold(0_u64, |units, digit| {
            units
                .checked_mul(10)
                .and_then(|units| units.checked_add(u64::from(digit - b'0')))
                .ok_or(TokenAmountError::Overflow)
        })?;
        if base_units == 0 {
            return Err(TokenAmountError::Zero);
        }
        Ok(Self {
            base_units,
            decimals,
        })
    }

    pub fn base_units(&self) -> u64 {
        self.base_units
    }

    pub fn decimals(&self) -> TokenDecimals {
        self.decimals
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn converts_ui_units_exactly() {
        for (input, decimals, units) in [
            ("1000", 6, 1_000_000_000),
            ("0.000001", 6, 1),
            ("01.2500", 2, 125),
            ("1.0", 0, 1),
            ("18446744073709.551615", 6, u64::MAX),
        ] {
            let amount = TokenAmount::from_ui_amount(input, TokenDecimals::new(decimals)).unwrap();
            assert_eq!(amount.base_units(), units);
            assert_eq!(amount.decimals().value(), decimals);
        }
        let smallest = format!("0.{}1", "0".repeat(254));
        assert_eq!(
            TokenAmount::from_ui_amount(&smallest, TokenDecimals::new(255))
                .unwrap()
                .base_units(),
            1
        );
    }

    #[test]
    fn rejects_invalid_inexact_zero_and_overflowing_amounts() {
        for invalid in ["", "-1", "+1", "1e6", "1.2.3", ".1", "1.", " 1"] {
            assert_eq!(
                TokenAmount::from_ui_amount(invalid, TokenDecimals::new(6)),
                Err(TokenAmountError::InvalidFormat)
            );
        }
        assert_eq!(
            TokenAmount::from_ui_amount("0.00", TokenDecimals::new(6)),
            Err(TokenAmountError::Zero)
        );
        assert_eq!(
            TokenAmount::from_ui_amount("0.0000001", TokenDecimals::new(6)),
            Err(TokenAmountError::ExcessPrecision {
                decimals: TokenDecimals::new(6)
            })
        );
        assert_eq!(
            TokenAmount::from_ui_amount("18446744073709.551616", TokenDecimals::new(6)),
            Err(TokenAmountError::Overflow)
        );
    }
}
