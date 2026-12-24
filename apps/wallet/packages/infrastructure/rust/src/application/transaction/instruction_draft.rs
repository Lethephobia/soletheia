use super::TransactionMemo;
use crate::application::{
    account::AccountAddress,
    nft::NftAssetId,
    token::{
        Lamports, MintAccountAddress, TokenAccountAddress, TokenAmount, TokenDecimals, TokenProgram,
    },
};

#[derive(Clone, Debug, PartialEq, Eq)]
pub enum InstructionDraft {
    TransferSol {
        source: AccountAddress,
        destination: AccountAddress,
        amount: Lamports,
    },
    TransferChecked {
        token_program: TokenProgram,
        source: TokenAccountAddress,
        mint: MintAccountAddress,
        destination: TokenAccountAddress,
        authority: AccountAddress,
        amount: TokenAmount,
        decimals: TokenDecimals,
    },
    CreateIdempotent {
        funder: AccountAddress,
        wallet: AccountAddress,
        token_program: TokenProgram,
        mint: MintAccountAddress,
    },
    Memo {
        memo: TransactionMemo,
    },
    CloseAccount {
        token_program: TokenProgram,
        account: TokenAccountAddress,
        destination: AccountAddress,
        owner: AccountAddress,
    },
    BurnChecked {
        token_program: TokenProgram,
        account: TokenAccountAddress,
        mint: MintAccountAddress,
        authority: AccountAddress,
        amount: TokenAmount,
        decimals: TokenDecimals,
    },
    MplCoreTransferV1 {
        asset: NftAssetId,
        collection: Option<AccountAddress>,
        payer: AccountAddress,
        authority: AccountAddress,
        new_owner: AccountAddress,
    },
}
