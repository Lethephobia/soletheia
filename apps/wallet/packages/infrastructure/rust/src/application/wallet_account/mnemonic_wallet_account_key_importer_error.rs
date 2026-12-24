use super::MnemonicWalletAccountKeyWriterError;
use crate::application::{keypair::KeypairDeriverError, mnemonic::MnemonicParserError};

#[derive(Debug, thiserror::Error)]
pub enum MnemonicWalletAccountKeyImporterError {
    #[error("account import requires Apple Keychain")]
    UnsupportedPlatform,

    #[error(transparent)]
    MnemonicParsing(#[from] MnemonicParserError),

    #[error(transparent)]
    KeypairDerivation(#[from] KeypairDeriverError),

    #[error(transparent)]
    WalletAccountWrite(#[from] MnemonicWalletAccountKeyWriterError),
}
