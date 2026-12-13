use crate::application::account::AccountAddress;

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum TokenProgram {
    Original,
    Token2022,
}

impl TokenProgram {
    // TokenkegQfeZyiNwAJbNbGKPFXCWuBvf9Ss623VQ5DA
    const ORIGINAL_PROGRAM_ID: AccountAddress = AccountAddress::new([
        6, 221, 246, 225, 215, 101, 161, 147, 217, 203, 225, 70, 206, 235, 121, 172, 28, 180, 133,
        237, 95, 91, 55, 145, 58, 140, 245, 133, 126, 255, 0, 169,
    ]);

    // TokenzQdBNbLqP5VEhdkAS6EPFLC1PHnBqCXEpPxuEb
    const TOKEN_2022_PROGRAM_ID: AccountAddress = AccountAddress::new([
        6, 221, 246, 225, 238, 117, 143, 222, 24, 66, 93, 188, 228, 108, 205, 218, 182, 26, 252,
        77, 131, 185, 13, 39, 254, 189, 249, 40, 216, 161, 139, 252,
    ]);

    pub const fn address(self) -> AccountAddress {
        match self {
            Self::Original => Self::ORIGINAL_PROGRAM_ID,
            Self::Token2022 => Self::TOKEN_2022_PROGRAM_ID,
        }
    }
}
