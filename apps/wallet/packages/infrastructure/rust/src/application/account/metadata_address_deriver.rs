use super::{AccountAddress, MetadataAddressDeriverError};
use crate::application::token::MintAccountAddress;

pub trait MetadataAddressDeriver {
    fn derive_metaplex_metadata(
        &self,
        mint: MintAccountAddress,
        edition: bool,
    ) -> Result<AccountAddress, MetadataAddressDeriverError>;

    fn derive_pmp_record(
        &self,
        program: AccountAddress,
        seed: [u8; 16],
        authority: Option<AccountAddress>,
    ) -> Result<AccountAddress, MetadataAddressDeriverError>;

    fn derive_anchor_idl(
        &self,
        program: AccountAddress,
    ) -> Result<AccountAddress, MetadataAddressDeriverError>;
}
