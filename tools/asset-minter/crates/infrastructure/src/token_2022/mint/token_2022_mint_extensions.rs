use asset_minter_application::{mint::MinterError, token::TokenExtension};
use solana_address::Address;
use solana_instruction::Instruction;
use spl_token_2022_interface::{
    ID,
    extension::{
        ExtensionType, Length, default_account_state, interest_bearing_mint, metadata_pointer,
        pausable, scaled_ui_amount, transfer_fee,
    },
    instruction::{
        initialize_mint_close_authority, initialize_non_transferable_mint,
        initialize_permanent_delegate,
    },
    state::{AccountState, Mint},
};
use spl_token_metadata_interface::state::TokenMetadata;

pub(crate) struct Token2022MintExtensions {
    pub(crate) space: usize,
    pub(crate) instructions: Vec<Instruction>,
}

impl Token2022MintExtensions {
    const TRANSFER_FEE_BPS: u16 = 25;
    const MAXIMUM_FEE: u64 = 1_000_000;
    const INTEREST_RATE_BPS: i16 = 350;
    const MULTIPLIER: f64 = 1.5;

    pub(crate) fn new(
        payer: &Address,
        mint: &Address,
        extensions: &[TokenExtension],
    ) -> Result<Self, MinterError> {
        TokenExtension::validate(extensions).map_err(MinterError::preparation)?;
        let mut types = vec![ExtensionType::MetadataPointer];
        let mut instructions = vec![
            metadata_pointer::instruction::initialize(&ID, mint, Some(*payer), Some(*mint))
                .map_err(MinterError::preparation)?,
        ];

        for extension in extensions {
            let (kind, initialize) = match extension {
                TokenExtension::TransferFeeConfig => (
                    ExtensionType::TransferFeeConfig,
                    transfer_fee::instruction::initialize_transfer_fee_config(
                        &ID,
                        mint,
                        Some(payer),
                        Some(payer),
                        Self::TRANSFER_FEE_BPS,
                        Self::MAXIMUM_FEE,
                    ),
                ),
                TokenExtension::InterestBearingConfig => (
                    ExtensionType::InterestBearingConfig,
                    interest_bearing_mint::instruction::initialize(
                        &ID,
                        mint,
                        Some(*payer),
                        Self::INTEREST_RATE_BPS,
                    ),
                ),
                TokenExtension::ScaledUiAmount => (
                    ExtensionType::ScaledUiAmount,
                    scaled_ui_amount::instruction::initialize(
                        &ID,
                        mint,
                        Some(*payer),
                        Self::MULTIPLIER,
                    ),
                ),
                TokenExtension::Pausable => (
                    ExtensionType::Pausable,
                    pausable::instruction::initialize(&ID, mint, payer),
                ),
                TokenExtension::MintCloseAuthority => (
                    ExtensionType::MintCloseAuthority,
                    initialize_mint_close_authority(&ID, mint, Some(payer)),
                ),
                TokenExtension::DefaultAccountState => (
                    ExtensionType::DefaultAccountState,
                    default_account_state::instruction::initialize_default_account_state(
                        &ID,
                        mint,
                        &AccountState::Initialized,
                    ),
                ),
                TokenExtension::NonTransferable => (
                    ExtensionType::NonTransferable,
                    initialize_non_transferable_mint(&ID, mint),
                ),
                TokenExtension::PermanentDelegate => (
                    ExtensionType::PermanentDelegate,
                    initialize_permanent_delegate(&ID, mint, payer),
                ),
            };
            types.push(kind);
            instructions.push(initialize.map_err(MinterError::preparation)?);
        }
        ExtensionType::check_for_invalid_mint_extension_combinations(&types)
            .map_err(MinterError::preparation)?;
        let space = ExtensionType::try_calculate_account_len::<Mint>(&types)
            .map_err(MinterError::preparation)?;
        Ok(Self {
            space,
            instructions,
        })
    }

    pub(crate) fn rent_space(&self, metadata: &TokenMetadata) -> Result<usize, MinterError> {
        // TokenMetadata reallocates the mint after InitializeMint2. Fund the final TLV size up front.
        Ok(self.space
            + size_of::<ExtensionType>()
            + size_of::<Length>()
            + borsh::object_length(metadata).map_err(MinterError::preparation)?)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn reserves_space_for_exactly_the_selected_extensions_and_metadata() {
        let mint = Address::from([1; 32]);
        let payer = Address::from([2; 32]);
        let metadata = TokenMetadata {
            mint,
            name: "Iris".into(),
            symbol: "IRIS".into(),
            uri: "https://example.test/iris".into(),
            ..TokenMetadata::default()
        };
        let extensions = Token2022MintExtensions::new(
            &payer,
            &mint,
            &[
                TokenExtension::TransferFeeConfig,
                TokenExtension::Pausable,
                TokenExtension::InterestBearingConfig,
                TokenExtension::DefaultAccountState,
                TokenExtension::MintCloseAuthority,
                TokenExtension::PermanentDelegate,
            ],
        )
        .unwrap();
        let expected = ExtensionType::try_calculate_account_len::<Mint>(&[
            ExtensionType::MetadataPointer,
            ExtensionType::TransferFeeConfig,
            ExtensionType::Pausable,
            ExtensionType::InterestBearingConfig,
            ExtensionType::DefaultAccountState,
            ExtensionType::MintCloseAuthority,
            ExtensionType::PermanentDelegate,
        ])
        .unwrap();
        assert_eq!(extensions.space, expected);
        assert_eq!(extensions.instructions.len(), 7);
        assert_eq!(
            extensions.rent_space(&metadata).unwrap(),
            expected + 4 + borsh::to_vec(&metadata).unwrap().len()
        );
    }
}
