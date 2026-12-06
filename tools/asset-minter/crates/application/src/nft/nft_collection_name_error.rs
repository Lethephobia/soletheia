#[derive(Debug, thiserror::Error)]
#[error("collection name must be 1–32 UTF-8 bytes without control characters")]
pub struct NftCollectionNameError;
