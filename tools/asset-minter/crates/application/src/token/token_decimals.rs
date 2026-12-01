use std::{fmt, num::ParseIntError, str::FromStr};

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub struct TokenDecimals(u8);

impl TokenDecimals {
    pub const fn new(value: u8) -> Self {
        Self(value)
    }

    pub fn value(self) -> u8 {
        self.0
    }
}

impl FromStr for TokenDecimals {
    type Err = ParseIntError;

    fn from_str(value: &str) -> Result<Self, Self::Err> {
        value.parse().map(Self)
    }
}

impl fmt::Display for TokenDecimals {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        self.0.fmt(f)
    }
}
