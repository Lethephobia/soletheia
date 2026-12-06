use std::{
    error::Error,
    io::{self, Write},
    path::Path,
};

use asset_minter_application::{
    fungible::{FungibleTokenMintRequest, MintedFungibleToken},
    mint::Minter,
    nft::{NftCollection, NftMintRequest},
    token::{TokenAmount, TokenExtension},
};
use asset_minter_infrastructure::solana::mint::{SolanaFungibleTokenMinter, SolanaNftMinter};
use clap::Parser;
use solana_keypair::{Keypair, read_keypair_file};

use crate::command::Command;

#[derive(Parser)]
#[command(version, about = "Mint Solana assets for wallet development")]
pub(crate) struct Cli {
    /// RPC endpoint. Local validators need Inscription with initialized shards and the programs for the selected standard.
    #[arg(long, global = true, default_value = "https://api.devnet.solana.com")]
    rpc_url: String,

    #[command(subcommand)]
    command: Command,
}

impl Cli {
    pub(crate) fn run(self) -> Result<(), Box<dyn Error>> {
        match self.command {
            Command::Nft {
                payer,
                recipient,
                standard,
                collection,
                collection_name,
            } => {
                let signer = Self::read_payer(&payer)?;
                let minter = SolanaNftMinter::new(self.rpc_url, signer);
                let nft = minter.mint(NftMintRequest {
                    standard: standard.into(),
                    collection: collection_name
                        .map(NftCollection::Create)
                        .or_else(|| collection.map(NftCollection::Existing)),
                    recipient,
                })?;
                let mut output = io::stdout().lock();
                writeln!(output, "Asset ID: {}", nft.asset_id)?;
                writeln!(output, "Recipient: {recipient}")?;
                if let Some(collection) = nft.collection {
                    writeln!(output, "Collection: {collection}")?;
                }
                writeln!(output, "Metadata inscription: {}", nft.metadata_inscription)?;
                writeln!(output, "Transaction signature: {}", nft.signature)?;
                Ok(())
            }
            Command::Fungible {
                program,
                payer,
                recipient,
                decimals,
                amount,
                extensions,
            } => {
                TokenExtension::validate(&extensions)?;
                let request = FungibleTokenMintRequest {
                    program,
                    recipient,
                    amount: TokenAmount::from_ui_amount(&amount, decimals)?,
                    extensions,
                };
                let signer = Self::read_payer(&payer)?;
                let minter = SolanaFungibleTokenMinter::new(self.rpc_url, signer);
                Self::mint_fungible(&minter, request, io::stdout().lock())
            }
        }
    }

    fn read_payer(path: &Path) -> Result<Keypair, Box<dyn Error>> {
        read_keypair_file(path).map_err(|error| {
            format!("could not read payer keypair {}: {error}", path.display()).into()
        })
    }

    fn mint_fungible(
        minter: &impl Minter<Request = FungibleTokenMintRequest, Output = MintedFungibleToken>,
        request: FungibleTokenMintRequest,
        mut output: impl Write,
    ) -> Result<(), Box<dyn Error>> {
        let issued = minter.mint(request)?;
        writeln!(output, "Mint: {}", issued.mint)?;
        writeln!(output, "Recipient token account: {}", issued.token_account)?;
        writeln!(output, "Transaction signature: {}", issued.signature)?;
        writeln!(
            output,
            "Metadata inscription: {}",
            issued.metadata_inscription
        )?;
        Ok(())
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use asset_minter_application::{
        account::AccountAddress,
        mint::MinterError,
        token::{MintAccountAddress, TokenAccountAddress, TokenDecimals, TokenProgram},
        transaction::TransactionSignature,
    };

    #[test]
    fn parses_the_application_token_program_and_rejects_unknown_programs() {
        let args = [
            "asset-minter",
            "fungible",
            "--payer",
            "payer.json",
            "--recipient",
            "11111111111111111111111111111111",
            "--decimals",
            "6",
            "--amount",
            "12.345",
        ];
        for extra in [vec![], vec!["--program", "token-2022"]] {
            let cli = Cli::try_parse_from(args.into_iter().chain(extra)).unwrap();
            let Command::Fungible {
                program, decimals, ..
            } = cli.command
            else {
                panic!("expected fungible command")
            };
            assert_eq!(program, TokenProgram::Token2022);
            assert_eq!(decimals, TokenDecimals::new(6));
        }
        let result = Cli::try_parse_from(args.into_iter().chain(["--program", "unknown"]));
        assert!(
            matches!(result, Err(error) if error.kind() == clap::error::ErrorKind::InvalidValue)
        );
    }

    #[test]
    fn parses_nft_standards_and_accepts_a_tree_only_for_compressed_nfts() {
        use asset_minter_application::nft::NftStandard;
        let address = "11111111111111111111111111111111";
        let args = [
            "asset-minter",
            "nft",
            "--payer",
            "payer.json",
            "--recipient",
            address,
        ];
        for (flags, expected) in [
            (vec!["token-2022"], NftStandard::Token2022),
            (vec!["token-metadata"], NftStandard::TokenMetadata),
            (vec!["programmable"], NftStandard::ProgrammableTokenMetadata),
            (vec!["core"], NftStandard::Core),
            (
                vec!["bubblegum-v2", "--tree", address],
                NftStandard::BubblegumV2 {
                    merkle_tree: address.parse().unwrap(),
                },
            ),
        ] {
            let cli = Cli::try_parse_from(args.into_iter().chain(flags)).unwrap();
            let Command::Nft {
                standard,
                recipient,
                ..
            } = cli.command
            else {
                panic!("expected NFT");
            };
            assert_eq!(NftStandard::from(standard), expected);
            assert_eq!(recipient.to_string(), address);
        }
        for invalid in [
            vec!["bubblegum-v2"],
            vec!["core", "--tree", address],
            vec!["token-2022", "--amount", "2"],
        ] {
            assert!(Cli::try_parse_from(args.into_iter().chain(invalid)).is_err());
        }
    }

    #[test]
    fn accepts_comma_separated_mint_extensions_and_rejects_unknown_names() {
        let args = [
            "asset-minter",
            "fungible",
            "--payer",
            "payer.json",
            "--recipient",
            "11111111111111111111111111111111",
            "--decimals",
            "6",
            "--amount",
            "1",
            "--extensions",
        ];
        let cli = Cli::try_parse_from(args.into_iter().chain(["transfer-fee,pausable"])).unwrap();
        let Command::Fungible { extensions, .. } = cli.command else {
            panic!("expected fungible command")
        };
        assert_eq!(
            extensions,
            [TokenExtension::TransferFeeConfig, TokenExtension::Pausable]
        );
        assert!(Cli::try_parse_from(args.into_iter().chain(["unknown"])).is_err());
    }

    #[test]
    fn creates_or_reuses_a_collection_but_never_both() {
        let address = "11111111111111111111111111111111";
        let args = [
            "asset-minter",
            "nft",
            "--payer",
            "payer.json",
            "--recipient",
            address,
        ];
        let cli = Cli::try_parse_from(args.into_iter().chain([
            "--collection-name",
            "First Light",
            "core",
        ]))
        .unwrap();
        let Command::Nft {
            collection_name: Some(name),
            collection: None,
            ..
        } = cli.command
        else {
            panic!("missing collection name")
        };
        assert_eq!(name.value(), "First Light");
        assert!(
            Cli::try_parse_from(
                args.into_iter()
                    .chain(["--collection", address, "programmable"])
            )
            .is_ok()
        );
        assert!(
            Cli::try_parse_from(args.into_iter().chain([
                "--collection-name",
                "First Light",
                "--collection",
                address,
                "core"
            ]))
            .is_err()
        );
    }

    #[test]
    fn accepts_an_injected_minter_and_prints_its_receipt() {
        struct RecordingMinter {
            received: std::cell::Cell<Option<FungibleTokenMintRequest>>,
            mint: MintAccountAddress,
            token_account: TokenAccountAddress,
            signature: TransactionSignature,
        }

        impl Minter for RecordingMinter {
            type Request = FungibleTokenMintRequest;
            type Output = MintedFungibleToken;

            fn mint(&self, request: Self::Request) -> Result<Self::Output, MinterError> {
                self.received.set(Some(request));
                Ok(MintedFungibleToken {
                    mint: self.mint,
                    token_account: self.token_account,
                    signature: self.signature,
                    metadata_inscription: AccountAddress::new([5; 32]),
                })
            }
        }

        let minter = RecordingMinter {
            received: std::cell::Cell::new(None),
            mint: MintAccountAddress::new(AccountAddress::new([1; 32])),
            token_account: TokenAccountAddress::new(AccountAddress::new([2; 32])),
            signature: TransactionSignature::new([3; 64]),
        };
        let request = FungibleTokenMintRequest {
            program: TokenProgram::Token2022,
            recipient: AccountAddress::new([4; 32]),
            extensions: vec![TokenExtension::Pausable],
            amount: TokenAmount::from_ui_amount("12.345", TokenDecimals::new(6)).unwrap(),
        };
        let mut output = Vec::new();
        Cli::mint_fungible(&minter, request.clone(), &mut output).unwrap();
        assert_eq!(minter.received.take(), Some(request));
        assert_eq!(
            String::from_utf8(output).unwrap(),
            format!(
                "Mint: {}\nRecipient token account: {}\nTransaction signature: {}\nMetadata inscription: {}\n",
                minter.mint,
                minter.token_account,
                minter.signature,
                AccountAddress::new([5; 32]),
            )
        );
    }
}
