#[derive(Debug, thiserror::Error)]
#[flutter_rust_bridge::frb(non_opaque)]
pub enum JsonDeserializerError {
    #[error("Invalid JSON")]
    InvalidJson,
}
