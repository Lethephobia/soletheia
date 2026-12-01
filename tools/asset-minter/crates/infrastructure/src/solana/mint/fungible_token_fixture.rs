use asset_minter_application::mint::MinterError;
use png::{BitDepth, ColorType, Encoder};
use solana_address::Address;
use spl_token_metadata_interface::state::TokenMetadata;

use crate::mpl_inscription::mint::InscriptionAccounts;

pub(super) struct FungibleTokenFixture {
    pub(super) metadata: TokenMetadata,
    pub(super) json: Vec<u8>,
    pub(super) png: Vec<u8>,
}

impl FungibleTokenFixture {
    const NAMES: [(&str, &str); 8] = [
        ("Fern", "FERN"),
        ("Iris", "IRIS"),
        ("Opal", "OPAL"),
        ("Reed", "REED"),
        ("Pine", "PINE"),
        ("Sage", "SAGE"),
        ("Lily", "LILY"),
        ("Jade", "JADE"),
    ];

    pub(super) fn new(
        mint: Address,
        payer: Address,
        accounts: &InscriptionAccounts,
        cluster: &str,
    ) -> Result<Self, MinterError> {
        let seed = mint.to_bytes();
        let (name, symbol) = Self::NAMES[usize::from(seed[0]) % Self::NAMES.len()];
        let base = format!("https://igw.metaplex.com/{cluster}/");
        let metadata = TokenMetadata {
            update_authority: payer.into(),
            mint,
            name: name.into(),
            symbol: symbol.into(),
            uri: format!("{base}{}", accounts.data),
            additional_metadata: Vec::new(),
        };
        // A sibling URI resolves against the JSON inscription on the same cluster.
        let json = serde_json::to_vec(&serde_json::json!({
            "name": name, "symbol": symbol, "description": "Test token",
            "image": accounts.image.to_string(),
        }))
        .map_err(MinterError::preparation)?;
        let png = Self::logo(&seed).map_err(MinterError::preparation)?;
        Ok(Self {
            metadata,
            json,
            png,
        })
    }

    fn logo(seed: &[u8; 32]) -> Result<Vec<u8>, png::EncodingError> {
        let mut bytes = Vec::new();
        let mut encoder = Encoder::new(&mut bytes, 8, 8);
        encoder.set_color(ColorType::Indexed);
        encoder.set_depth(BitDepth::One);
        encoder.set_palette(vec![
            seed[1] / 2,
            seed[2] / 2,
            seed[3] / 2,
            128 + seed[4] / 2,
            128 + seed[5] / 2,
            128 + seed[6] / 2,
        ]);
        let mut writer = encoder.write_header()?;
        writer.write_image_data(&[0x33, 0x33, 0xcc, 0xcc, 0x33, 0x33, 0xcc, 0xcc])?;
        writer.finish()?;
        Ok(bytes)
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::io::Cursor;

    #[test]
    fn links_the_token_metadata_to_matching_json_and_a_decodable_logo() {
        let mint = Address::from([3; 32]);
        let payer = Address::from([5; 32]);
        let accounts = InscriptionAccounts::new(Address::from([6; 32]));
        let fixture = FungibleTokenFixture::new(mint, payer, &accounts, "devnet").unwrap();
        assert_eq!(
            fixture.metadata.uri,
            format!("https://igw.metaplex.com/devnet/{}", accounts.data)
        );
        assert_eq!(fixture.metadata.mint, mint);
        assert_eq!(
            Option::<Address>::from(fixture.metadata.update_authority),
            Some(payer)
        );

        let json: serde_json::Value = serde_json::from_slice(&fixture.json).unwrap();
        assert_eq!(json["name"], fixture.metadata.name);
        assert_eq!(json["symbol"], fixture.metadata.symbol);
        assert!(json["description"].as_str().is_some_and(|s| !s.is_empty()));
        assert_eq!(json["image"], accounts.image.to_string());

        let mut decoder = png::Decoder::new(Cursor::new(&fixture.png))
            .read_info()
            .unwrap();
        let mut pixels = vec![0; decoder.output_buffer_size().unwrap()];
        let info = decoder.next_frame(&mut pixels).unwrap();
        assert_eq!((info.width, info.height), (8, 8));
        assert_eq!(pixels, [0x33, 0x33, 0xcc, 0xcc, 0x33, 0x33, 0xcc, 0xcc]);
        let other =
            FungibleTokenFixture::new(Address::from([20; 32]), payer, &accounts, "devnet").unwrap();
        assert_ne!(fixture.png, other.png);
    }
}
