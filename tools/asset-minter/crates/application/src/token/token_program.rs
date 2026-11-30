use std::{fmt, str::FromStr};

use super::InvalidTokenProgram;

#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum TokenProgram {
    Token2022,
}

impl TokenProgram {
    pub const ALL: [Self; 1] = [Self::Token2022];

    pub const fn as_str(self) -> &'static str {
        match self {
            Self::Token2022 => "token-2022",
        }
    }
}

impl fmt::Display for TokenProgram {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(self.as_str())
    }
}

impl FromStr for TokenProgram {
    type Err = InvalidTokenProgram;

    fn from_str(value: &str) -> Result<Self, Self::Err> {
        Self::ALL
            .into_iter()
            .find(|program| program.as_str() == value)
            .ok_or(InvalidTokenProgram)
    }
}
