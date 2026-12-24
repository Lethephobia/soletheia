use super::{KeypairParserError, WalletAccountKeypair};

pub trait KeypairParser {
    fn parse(&self, input: &str) -> Result<WalletAccountKeypair, KeypairParserError>;
}
