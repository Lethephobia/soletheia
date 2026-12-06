mod support;

use asset_minter_application::{
    account::AccountAddress,
    fungible::FungibleTokenMintRequest,
    mint::Minter,
    token::{TokenAmount, TokenDecimals, TokenExtension, TokenProgram},
};
use asset_minter_infrastructure::solana::mint::SolanaFungibleTokenMinter;
use solana_address::Address;
use solana_keypair::Keypair;
use solana_signer::Signer;
use spl_token_2022_interface::{
    extension::{
        BaseStateWithExtensions, ExtensionType, StateWithExtensions,
        interest_bearing_mint::InterestBearingConfig, scaled_ui_amount::ScaledUiAmountConfig,
        transfer_fee::TransferFeeConfig,
    },
    state::{Account, Mint},
};
use spl_token_metadata_interface::state::TokenMetadata;
use std::error::Error;

#[test]
#[ignore = "requires a local validator with funded faucet and inscription shards"]
fn issues_tokens_with_compatible_mint_and_ata_extensions() -> Result<(), Box<dyn Error>> {
    let (url, rpc, payer) = support::funded_validator()?;
    let minter = SolanaFungibleTokenMinter::new(url, payer);
    let recipient = Keypair::new().pubkey();
    for extensions in [
        vec![],
        vec![
            TokenExtension::TransferFeeConfig,
            TokenExtension::Pausable,
            TokenExtension::InterestBearingConfig,
            TokenExtension::MintCloseAuthority,
            TokenExtension::DefaultAccountState,
            TokenExtension::PermanentDelegate,
            TokenExtension::NonTransferable,
        ],
        vec![
            TokenExtension::NonTransferable,
            TokenExtension::ScaledUiAmount,
        ],
    ] {
        let token = minter.mint(FungibleTokenMintRequest {
            program: TokenProgram::Token2022,
            recipient: AccountAddress::new(recipient.to_bytes()),
            amount: TokenAmount::from_ui_amount("12.345", TokenDecimals::new(6))?,
            extensions: extensions.clone(),
        })?;
        let mint = Address::from(*token.mint.value().value());
        let data = rpc.get_account_data(&mint)?;
        let state = StateWithExtensions::<Mint>::unpack(&data)?;
        assert_eq!(state.base.supply, 12_345_000);
        let metadata = state.get_variable_len_extension::<TokenMetadata>()?;
        assert_eq!(metadata.mint, mint);
        assert!(
            metadata
                .uri
                .ends_with(&token.metadata_inscription.to_string())
        );
        let types = state.get_extension_types()?;
        assert!(types.contains(&ExtensionType::MetadataPointer));
        assert_eq!(types.len(), 2 + extensions.len());
        let ata = Address::from(*token.token_account.value().value());
        let data = rpc.get_account_data(&ata)?;
        let account = StateWithExtensions::<Account>::unpack(&data)?;
        assert_eq!(account.base.owner, recipient);
        assert_eq!(account.base.mint, mint);
        assert_eq!(account.base.amount, state.base.supply);
        let account_types = account.get_extension_types()?;
        if extensions.contains(&TokenExtension::TransferFeeConfig) {
            let fee = state
                .get_extension::<TransferFeeConfig>()?
                .newer_transfer_fee;
            assert_eq!(u16::from(fee.transfer_fee_basis_points), 25);
            assert_eq!(u64::from(fee.maximum_fee), 1_000_000);
            assert_eq!(
                i16::from(state.get_extension::<InterestBearingConfig>()?.current_rate),
                350
            );
            for kind in [
                ExtensionType::Pausable,
                ExtensionType::MintCloseAuthority,
                ExtensionType::DefaultAccountState,
                ExtensionType::PermanentDelegate,
            ] {
                assert!(types.contains(&kind));
            }
            assert!(account_types.contains(&ExtensionType::TransferFeeAmount));
            assert!(account_types.contains(&ExtensionType::PausableAccount));
        }
        if extensions.contains(&TokenExtension::ScaledUiAmount) {
            assert_eq!(
                f64::from(state.get_extension::<ScaledUiAmountConfig>()?.multiplier),
                1.5
            );
        }
        if extensions.contains(&TokenExtension::NonTransferable) {
            assert!(types.contains(&ExtensionType::NonTransferable));
            assert!(account_types.contains(&ExtensionType::NonTransferableAccount));
        }
    }
    Ok(())
}
