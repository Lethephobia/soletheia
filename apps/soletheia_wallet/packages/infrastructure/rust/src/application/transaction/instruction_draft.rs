use crate::application::{
    account::AccountAddress,
    token::{
        Lamports, MintAccountAddress, TokenAccountAddress, TokenAmount, TokenDecimals, TokenProgram,
    },
};

#[derive(Clone, Debug, PartialEq, Eq)]
pub enum InstructionDraft {
    SystemTransfer {
        from: AccountAddress,
        to: AccountAddress,
        lamports: Lamports,
    },
    TokenTransferChecked {
        token_program: TokenProgram,
        source: TokenAccountAddress,
        mint: MintAccountAddress,
        destination: TokenAccountAddress,
        authority: AccountAddress,
        amount: TokenAmount,
        decimals: TokenDecimals,
    },
    CreateAssociatedTokenAccount {
        payer: AccountAddress,
        owner: AccountAddress,
        token_program: TokenProgram,
        mint: MintAccountAddress,
    },
}
