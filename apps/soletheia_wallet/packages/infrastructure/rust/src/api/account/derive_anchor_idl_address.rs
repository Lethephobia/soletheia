use crate::application::account::{
    AccountAddress, MetadataAddressDeriver, MetadataAddressDeriverError,
};
use crate::infrastructure::solana::account::SolanaMetadataAddressDeriver;

pub fn derive_anchor_idl_address(
    program: AccountAddress,
) -> Result<AccountAddress, MetadataAddressDeriverError> {
    SolanaMetadataAddressDeriver.derive_anchor_idl(program)
}
