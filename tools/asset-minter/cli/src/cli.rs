use std::{
    error::Error,
    io::{self, Write},
};

use asset_minter_application::{
    fungible::{FungibleTokenMintRequest, MintedFungibleToken},
    mint::Minter,
    token::TokenAmount,
};
use asset_minter_infrastructure::solana::mint::SolanaFungibleTokenMinter;
use clap::Parser;
use solana_keypair::read_keypair_file;

use crate::command::Command;

#[derive(Parser)]
#[command(version, about = "Mint Solana assets for wallet development")]
pub(crate) struct Cli {
    /// RPC endpoint. Local validators need the Metaplex Inscription program and its shards.
    #[arg(long, global = true, default_value = "https://api.devnet.solana.com")]
    rpc_url: String,

    #[command(subcommand)]
    command: Command,
}

impl Cli {
    pub(crate) fn run(self) -> Result<(), Box<dyn Error>> {
        match self.command {
            Command::Fungible {
                program,
                payer,
                recipient,
                decimals,
                amount,
            } => {
                let request = FungibleTokenMintRequest {
                    program,
                    recipient,
                    amount: TokenAmount::from_ui_amount(&amount, decimals)?,
                };
                let signer = read_keypair_file(&payer).map_err(|error| {
                    format!("could not read payer keypair {}: {error}", payer.display())
                })?;
                let minter = SolanaFungibleTokenMinter::new(self.rpc_url, signer);
                Self::mint_fungible(&minter, request, io::stdout().lock())
            }
        }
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
            } = cli.command;
            assert_eq!(program, TokenProgram::Token2022);
            assert_eq!(decimals, TokenDecimals::new(6));
        }
        let result = Cli::try_parse_from(args.into_iter().chain(["--program", "unknown"]));
        assert!(
            matches!(result, Err(error) if error.kind() == clap::error::ErrorKind::InvalidValue)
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
            amount: TokenAmount::from_ui_amount("12.345", TokenDecimals::new(6)).unwrap(),
        };
        let mut output = Vec::new();
        Cli::mint_fungible(&minter, request, &mut output).unwrap();
        assert_eq!(minter.received.get(), Some(request));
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
