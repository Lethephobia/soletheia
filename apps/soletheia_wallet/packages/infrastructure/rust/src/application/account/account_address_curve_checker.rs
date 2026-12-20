use super::AccountAddress;

pub trait AccountAddressCurveChecker {
    fn is_on_curve(&self, address: AccountAddress) -> bool;
}
