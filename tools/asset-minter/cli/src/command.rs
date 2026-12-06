use std::path::PathBuf;

use asset_minter_application::{
    account::AccountAddress,
    nft::NftCollectionName,
    token::{TokenDecimals, TokenExtension, TokenProgram},
};
use clap::{
    Subcommand,
    builder::{PossibleValuesParser, TypedValueParser},
};

use crate::nft_command::NftCommand;

#[derive(Subcommand)]
pub(crate) enum Command {
    /// Issue one NFT with inscribed metadata and artwork to a wallet.
    Nft {
        /// JSON keypair for the fee payer and issuing authority.
        #[arg(long, value_name = "KEYPAIR_FILE")]
        payer: PathBuf,

        /// Wallet that will own the NFT.
        #[arg(long)]
        recipient: AccountAddress,

        /// Create a new Metaplex collection for this NFT and print its address.
        #[arg(long, conflicts_with = "collection")]
        collection_name: Option<NftCollectionName>,

        /// Reuse a Metaplex collection controlled by the payer.
        #[arg(long)]
        collection: Option<AccountAddress>,

        #[command(subcommand)]
        standard: NftCommand,
    },
    /// Mint a fungible token with an on-chain metadata inscription and PNG logo.
    Fungible {
        #[arg(long, default_value_t = TokenProgram::Token2022, value_parser = Self::token_program_parser())]
        program: TokenProgram,

        /// Solana JSON keypair file for the fee payer and mint authority.
        #[arg(long, value_name = "KEYPAIR_FILE")]
        payer: PathBuf,

        /// Wallet address that receives the new tokens in its associated token account.
        #[arg(long)]
        recipient: AccountAddress,

        /// Number of decimal places on the mint.
        #[arg(long)]
        decimals: TokenDecimals,

        /// Positive amount before interest or UI scaling (e.g. 12.345 with 6 decimals).
        #[arg(long)]
        amount: String,

        /// Extra mint extensions, comma-separated. Omit for metadata only.
        #[arg(long, value_delimiter = ',', value_parser = Self::token_extension_parser())]
        extensions: Vec<TokenExtension>,
    },
}

impl Command {
    fn token_extension_parser() -> impl TypedValueParser<Value = TokenExtension> {
        PossibleValuesParser::new(TokenExtension::ALL.map(TokenExtension::as_str))
            .try_map(|value| value.parse::<TokenExtension>())
    }

    fn token_program_parser() -> impl TypedValueParser<Value = TokenProgram> {
        PossibleValuesParser::new(TokenProgram::ALL.map(TokenProgram::as_str))
            .try_map(|value| value.parse::<TokenProgram>())
    }
}
