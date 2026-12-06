#[derive(Debug, thiserror::Error)]
pub enum TokenExtensionError {
    #[error("unknown Token-2022 mint extension")]
    Unknown,

    #[error("duplicate mint extension: {0}")]
    Duplicate(&'static str),

    #[error("cannot combine {0} with {1}")]
    Incompatible(&'static str, &'static str),
}
