use crate::application::account::{
    AccountAddress, MetadataAddressDeriver, MetadataAddressDeriverError,
};
use crate::infrastructure::solana::account::SolanaMetadataAddressDeriver;

pub fn derive_pmp_record_address(
    program: AccountAddress,
    seed: [u8; 16],
    authority: Option<AccountAddress>,
) -> Result<AccountAddress, MetadataAddressDeriverError> {
    SolanaMetadataAddressDeriver.derive_pmp_record(program, seed, authority)
}
