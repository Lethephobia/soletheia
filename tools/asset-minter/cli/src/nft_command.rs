use asset_minter_application::{account::AccountAddress, nft::NftStandard};
use clap::Subcommand;

#[derive(Subcommand)]
pub(crate) enum NftCommand {
    /// Fixed-supply Token-2022 mint with its own TokenMetadata extension.
    #[command(name = "token-2022")]
    Token2022,
    /// Metaplex Token Metadata NFT with a master edition.
    TokenMetadata,
    /// Programmable Token Metadata NFT without a transfer ruleset.
    Programmable,
    /// Standalone Metaplex Core asset.
    Core,
    /// Compressed NFT in an existing Bubblegum V2 tree.
    BubblegumV2 {
        /// Merkle tree address. The payer must be allowed to mint into the tree.
        #[arg(long)]
        tree: AccountAddress,
    },
}

impl From<NftCommand> for NftStandard {
    fn from(command: NftCommand) -> Self {
        match command {
            NftCommand::Token2022 => Self::Token2022,
            NftCommand::TokenMetadata => Self::TokenMetadata,
            NftCommand::Programmable => Self::ProgrammableTokenMetadata,
            NftCommand::Core => Self::Core,
            NftCommand::BubblegumV2 { tree } => Self::BubblegumV2 { merkle_tree: tree },
        }
    }
}
