use std::str::FromStr;

use super::TokenExtensionError;

/// Optional mint extensions. MetadataPointer and TokenMetadata are always present.
#[derive(Clone, Copy, Debug, Eq, PartialEq)]
pub enum TokenExtension {
    TransferFeeConfig,
    InterestBearingConfig,
    ScaledUiAmount,
    Pausable,
    MintCloseAuthority,
    DefaultAccountState,
    NonTransferable,
    PermanentDelegate,
}

impl TokenExtension {
    pub const ALL: [Self; 8] = [
        Self::TransferFeeConfig,
        Self::InterestBearingConfig,
        Self::ScaledUiAmount,
        Self::Pausable,
        Self::MintCloseAuthority,
        Self::DefaultAccountState,
        Self::NonTransferable,
        Self::PermanentDelegate,
    ];

    pub const fn as_str(self) -> &'static str {
        match self {
            Self::TransferFeeConfig => "transfer-fee",
            Self::InterestBearingConfig => "interest-bearing",
            Self::ScaledUiAmount => "scaled-ui-amount",
            Self::Pausable => "pausable",
            Self::MintCloseAuthority => "mint-close-authority",
            Self::DefaultAccountState => "default-account-state",
            Self::NonTransferable => "non-transferable",
            Self::PermanentDelegate => "permanent-delegate",
        }
    }

    pub fn validate(extensions: &[Self]) -> Result<(), TokenExtensionError> {
        for (index, extension) in extensions.iter().enumerate() {
            if extensions[..index].contains(extension) {
                return Err(TokenExtensionError::Duplicate(extension.as_str()));
            }
        }
        if extensions.contains(&Self::InterestBearingConfig)
            && extensions.contains(&Self::ScaledUiAmount)
        {
            return Err(TokenExtensionError::Incompatible(
                Self::InterestBearingConfig.as_str(),
                Self::ScaledUiAmount.as_str(),
            ));
        }
        Ok(())
    }
}

impl FromStr for TokenExtension {
    type Err = TokenExtensionError;

    fn from_str(text: &str) -> Result<Self, Self::Err> {
        Self::ALL
            .into_iter()
            .find(|extension| extension.as_str() == text)
            .ok_or(TokenExtensionError::Unknown)
    }
}

#[cfg(test)]
mod tests {
    use super::TokenExtension::*;

    #[test]
    fn rejects_duplicates_and_incompatible_combinations() {
        for pair in [
            [Pausable, Pausable],
            [ScaledUiAmount, InterestBearingConfig],
        ] {
            assert!(super::TokenExtension::validate(&pair).is_err());
        }
    }
}
