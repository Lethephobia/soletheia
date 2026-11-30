#[derive(Debug, thiserror::Error)]
#[error("unsupported token program")]
pub struct InvalidTokenProgram;
