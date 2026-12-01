use asset_minter_application::mint::MinterError;
use solana_address::Address;
use solana_instruction::{AccountMeta, Instruction};
use solana_system_interface::program as system_program;

/// Storage instructions from the [Metaplex Inscription interface](https://github.com/metaplex-foundation/mpl-inscription/tree/main/clients/js/src/generated).
/// The upstream Rust builders use the Solana 1.16 instruction type.
pub(crate) struct InscriptionAccounts {
    pub(crate) data: Address,
    pub(crate) image: Address,
    metadata: Address,
    shard: Address,
}

impl InscriptionAccounts {
    const PROGRAM: Address = Address::from_str_const("1NSCRfGeyo7wPUazGbaPBUsTM49e1k2aXewHGARfzSo");
    const INITIALIZE: u8 = 0;
    const WRITE_DATA: u8 = 3;
    const INITIALIZE_ASSOCIATED_INSCRIPTION: u8 = 8;
    const SHARD_COUNT: u8 = 32;
    const IMAGE_TAG: &str = "image/png";

    pub(crate) fn new(data: Address) -> Self {
        let program = Self::PROGRAM;
        let metadata = Address::find_program_address(
            &[b"Inscription", program.as_ref(), data.as_ref()],
            &program,
        )
        .0;
        let image = Address::find_program_address(
            &[
                b"Inscription",
                b"Association",
                Self::IMAGE_TAG.as_bytes(),
                metadata.as_ref(),
            ],
            &program,
        )
        .0;
        let shard_number = data.as_ref()[0] % Self::SHARD_COUNT;
        let shard = Address::find_program_address(
            &[b"Inscription", b"Shard", program.as_ref(), &[shard_number]],
            &program,
        )
        .0;
        Self {
            data,
            metadata,
            image,
            shard,
        }
    }

    pub(crate) fn instructions(
        &self,
        payer: Address,
        json: &[u8],
        png: &[u8],
    ) -> Result<[Instruction; 4], MinterError> {
        let payer_meta = AccountMeta::new(payer, true);
        let authority = AccountMeta::new_readonly(payer, true);
        let system = AccountMeta::new_readonly(system_program::ID, false);
        let metadata = AccountMeta::new(self.metadata, false);
        let initialize = Instruction::new_with_bytes(
            Self::PROGRAM,
            &[Self::INITIALIZE],
            vec![
                AccountMeta::new(self.data, true),
                metadata.clone(),
                AccountMeta::new(self.shard, false),
                payer_meta.clone(),
                authority.clone(),
                system.clone(),
            ],
        );
        let associate_data =
            borsh::to_vec(&(Self::INITIALIZE_ASSOCIATED_INSCRIPTION, Self::IMAGE_TAG))
                .map_err(MinterError::preparation)?;
        let associate = Instruction::new_with_bytes(
            Self::PROGRAM,
            &associate_data,
            vec![
                AccountMeta::new_readonly(self.data, false),
                metadata.clone(),
                AccountMeta::new(self.image, false),
                payer_meta,
                authority,
                system,
            ],
        );
        Ok([
            initialize,
            associate,
            self.write(payer, self.data, None, json)?,
            self.write(payer, self.image, Some(Self::IMAGE_TAG), png)?,
        ])
    }

    fn write(
        &self,
        payer: Address,
        target: Address,
        tag: Option<&str>,
        value: &[u8],
    ) -> Result<Instruction, MinterError> {
        let data = borsh::to_vec(&(Self::WRITE_DATA, tag, 0u64, value))
            .map_err(MinterError::preparation)?;
        Ok(Instruction::new_with_bytes(
            Self::PROGRAM,
            &data,
            vec![
                AccountMeta::new(target, false),
                AccountMeta::new(self.metadata, false),
                AccountMeta::new(payer, true),
                AccountMeta::new_readonly(payer, true),
                AccountMeta::new_readonly(system_program::ID, false),
            ],
        ))
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn derives_the_deployed_shard_using_a_single_byte_seed() {
        let accounts = InscriptionAccounts::new(Address::from([0; 32]));
        assert_eq!(
            accounts.shard,
            Address::from_str_const("GSp4Gw1zdtfMeV731F1kg8i3zv2y1vFfzLopdFuBMwMi")
        );
    }
}
