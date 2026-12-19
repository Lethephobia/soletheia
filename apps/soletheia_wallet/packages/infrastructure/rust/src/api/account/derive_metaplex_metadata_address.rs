use crate::application::account::{
    AccountAddress, MetadataAddressDeriver, MetadataAddressDeriverError,
};
use crate::application::token::MintAccountAddress;
use crate::infrastructure::solana::account::SolanaMetadataAddressDeriver;

pub fn derive_metaplex_metadata_address(
    mint: MintAccountAddress,
    edition: bool,
) -> Result<AccountAddress, MetadataAddressDeriverError> {
    SolanaMetadataAddressDeriver.derive_metaplex_metadata(mint, edition)
}
