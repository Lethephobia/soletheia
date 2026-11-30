use super::MinterError;

pub trait Minter {
    type Request;
    type Output;

    fn mint(&self, request: Self::Request) -> Result<Self::Output, MinterError>;
}
