#[derive(Debug, thiserror::Error)]
#[flutter_rust_bridge::frb(non_opaque)]
pub enum MetadataAddressDeriverError {
    #[error("no valid program derived address")]
    NoProgramAddress,

    #[error("invalid legacy Anchor IDL address owner")]
    InvalidIdlOwner,
}
