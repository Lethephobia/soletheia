use crate::application::account::{
    AccountAddress, MetadataAddressDeriver, MetadataAddressDeriverError,
};
use crate::application::token::MintAccountAddress;
use solana_address::Address;

pub struct SolanaMetadataAddressDeriver;

impl MetadataAddressDeriver for SolanaMetadataAddressDeriver {
    fn derive_metaplex_metadata(
        &self,
        mint: MintAccountAddress,
        edition: bool,
    ) -> Result<AccountAddress, MetadataAddressDeriverError> {
        let program = Address::from_str_const("metaqbxxUerdq28cj1RbAWkYQm3ybzjb6a8bt518x1s");
        let mint = mint.value();
        let seeds: [&[u8]; 4] = [b"metadata", program.as_ref(), mint.value(), b"edition"];
        let seeds = if edition { &seeds[..] } else { &seeds[..3] };
        let (address, _) = Address::try_find_program_address(seeds, &program)
            .ok_or(MetadataAddressDeriverError::NoProgramAddress)?;
        Ok(AccountAddress::new(address.to_bytes()))
    }

    fn derive_pmp_record(
        &self,
        program: AccountAddress,
        seed: [u8; 16],
        authority: Option<AccountAddress>,
    ) -> Result<AccountAddress, MetadataAddressDeriverError> {
        let pmp = Address::from_str_const("ProgM6JCCvbYkfKqJYHePx4xxSUSqJp7rh8Lyv7nk7S");
        let (address, _) = match authority {
            Some(authority) => Address::try_find_program_address(
                &[program.value(), authority.value(), &seed],
                &pmp,
            ),
            None => Address::try_find_program_address(&[program.value(), &seed], &pmp),
        }
        .ok_or(MetadataAddressDeriverError::NoProgramAddress)?;
        Ok(AccountAddress::new(address.to_bytes()))
    }

    fn derive_anchor_idl(
        &self,
        program: AccountAddress,
    ) -> Result<AccountAddress, MetadataAddressDeriverError> {
        let owner = Address::from(*program.value());
        let (base, _) = Address::try_find_program_address(&[], &owner)
            .ok_or(MetadataAddressDeriverError::NoProgramAddress)?;
        let address = Address::create_with_seed(&base, "anchor:idl", &owner)
            .map_err(|_| MetadataAddressDeriverError::InvalidIdlOwner)?;
        Ok(AccountAddress::new(address.to_bytes()))
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    const PROGRAM: AccountAddress = AccountAddress::new(
        Address::from_str_const("So11111111111111111111111111111111111111112").to_bytes(),
    );

    #[test]
    fn derives_metadata_and_edition() -> Result<(), MetadataAddressDeriverError> {
        for (edition, expected) in [
            (false, "6dM4TqWyWJsbx7obrdLcviBkTafD5E8av61zfU6jq57X"),
            (true, "7r1W5yu5i7ev1wPNGsNuRLcdKW1sCy2x4rwyQkdi9ew2"),
        ] {
            let actual = SolanaMetadataAddressDeriver
                .derive_metaplex_metadata(MintAccountAddress::new(PROGRAM), edition)?;
            assert_eq!(
                *actual.value(),
                Address::from_str_const(expected).to_bytes()
            );
        }
        Ok(())
    }

    #[test]
    fn derives_canonical_and_authority_specific_records() -> Result<(), MetadataAddressDeriverError>
    {
        let authority = Some(AccountAddress::new([0; 32]));
        for (name, authority, expected) in [
            (
                "security",
                None,
                "8K3Pg9RicMEbPZmDBxMutp1dAD8qMWxA1JPJHPvnrfoj",
            ),
            (
                "security",
                authority,
                "D6im6A6GpdYtt4rgVGjnh6hHnvyJ7tyWndDBDu3RFVBs",
            ),
            ("idl", None, "DuknyMyjEb7w6uHW2Fq71NhT2CBk5GmNenR2uQwcsHvp"),
            (
                "idl",
                authority,
                "Cue6ePKKXzHC78vgqv31SmEKXcgCBeGG6LDC969YsN6n",
            ),
        ] {
            let mut seed = [0; 16];
            seed[..name.len()].copy_from_slice(name.as_bytes());
            let actual =
                SolanaMetadataAddressDeriver.derive_pmp_record(PROGRAM, seed, authority)?;
            assert_eq!(
                *actual.value(),
                Address::from_str_const(expected).to_bytes()
            );
        }
        Ok(())
    }

    #[test]
    fn derives_seeded_anchor_idl() -> Result<(), MetadataAddressDeriverError> {
        let address = SolanaMetadataAddressDeriver.derive_anchor_idl(PROGRAM)?;
        assert_eq!(
            *address.value(),
            Address::from_str_const("9bhmGy1SK2PQ8E6hXocp5tK43MViv14gr1yQa1qMt8Jx").to_bytes()
        );
        Ok(())
    }
}
