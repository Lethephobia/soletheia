use asset_minter_application::{mint::MinterError, nft::NftCollectionName};
use png::{BitDepth, ColorType, Encoder};
use solana_address::Address;

use crate::mpl_inscription::mint::InscriptionAccounts;

pub(crate) struct AssetFixture {
    pub(crate) name: String,
    pub(crate) symbol: &'static str,
    pub(crate) uri: String,
    pub(crate) json: Vec<u8>,
    pub(crate) png: Vec<u8>,
}

impl AssetFixture {
    pub(crate) const ROYALTY_BPS: u16 = 250;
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

    pub(crate) fn cluster_name(genesis_hash: &str) -> &'static str {
        match genesis_hash {
            "5eykt4UsFv8P8NJdTREpY1vzqKqZKvdpKuc147dw2N9d" => "mainnet",
            "EtWTRABZaYq6iMfeYKouRu166VU2xqa1wcaWoxPkrZBG" => "devnet",
            "4uhcVJyU9pJkvQyS88uRDiswHXSCkY3zQawwpjk2NsNY" => "testnet",
            _ => "localnet",
        }
    }

    pub(crate) fn fungible(
        seed: Address,
        accounts: &InscriptionAccounts,
        cluster: &str,
    ) -> Result<Self, MinterError> {
        let (name, symbol) = Self::identity(seed);
        Self::build(
            seed,
            accounts,
            cluster,
            name.to_owned(),
            symbol,
            serde_json::json!({"description":"Test token"}),
        )
    }

    pub(crate) fn nft(
        seed: Address,
        accounts: &InscriptionAccounts,
        cluster: &str,
    ) -> Result<Self, MinterError> {
        let bytes = seed.to_bytes();
        let (name, symbol) = Self::identity(seed);
        let number = u16::from_le_bytes([bytes[7], bytes[8]]) % 10_000 + 1;
        let [_, _, _, r, g, b] = Self::palette(&bytes);
        let palette = format!("#{r:02X}{g:02X}{b:02X}");
        let rarity = match bytes[9] % 10 {
            0 => "Legendary",
            1..=3 => "Rare",
            _ => "Common",
        };
        let image = accounts.image.to_string();
        let traits = serde_json::json!({
            "description": format!("A two-tone pixel study of {name}, number {number}."),
            "attributes": [
                {"trait_type": "Motif", "value": name},
                {"trait_type": "Palette", "value": palette},
                {"trait_type": "Rarity", "value": rarity},
                {"trait_type": "Level", "value": bytes[10] % 100 + 1},
            ],
            "properties": {"category": "image", "files": [{"uri": image, "type": "image/png"}]},
        });
        Self::build(
            seed,
            accounts,
            cluster,
            format!("{name} #{number}"),
            symbol,
            traits,
        )
    }

    pub(crate) fn collection(
        seed: Address,
        accounts: &InscriptionAccounts,
        cluster: &str,
        name: &NftCollectionName,
    ) -> Result<Self, MinterError> {
        Self::build(
            seed,
            accounts,
            cluster,
            name.value().to_owned(),
            "ART",
            serde_json::json!({
                "description": format!("{} pixel art collection", name.value()),
            }),
        )
    }

    fn identity(seed: Address) -> (&'static str, &'static str) {
        Self::NAMES[usize::from(seed.as_ref()[0]) % Self::NAMES.len()]
    }

    fn build(
        seed: Address,
        accounts: &InscriptionAccounts,
        cluster: &str,
        name: String,
        symbol: &'static str,
        mut document: serde_json::Value,
    ) -> Result<Self, MinterError> {
        let uri = format!("https://igw.metaplex.com/{cluster}/{}", accounts.data);
        // Sibling URIs resolve against the JSON inscription on the same cluster.
        document["name"] = serde_json::Value::String(name.clone());
        document["symbol"] = serde_json::Value::String(symbol.into());
        document["image"] = serde_json::Value::String(accounts.image.to_string());
        let json = serde_json::to_vec(&document).map_err(MinterError::preparation)?;
        let png = Self::logo(&seed.to_bytes()).map_err(MinterError::preparation)?;
        Ok(Self {
            name,
            symbol,
            uri,
            json,
            png,
        })
    }

    fn palette(seed: &[u8; 32]) -> [u8; 6] {
        [
            seed[1] / 2,
            seed[2] / 2,
            seed[3] / 2,
            128 + seed[4] / 2,
            128 + seed[5] / 2,
            128 + seed[6] / 2,
        ]
    }

    fn logo(seed: &[u8; 32]) -> Result<Vec<u8>, png::EncodingError> {
        let mut bytes = Vec::new();
        let mut encoder = Encoder::new(&mut bytes, 8, 8);
        encoder.set_color(ColorType::Indexed);
        encoder.set_depth(BitDepth::One);
        encoder.set_palette(Self::palette(seed).to_vec());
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
    fn generates_matching_numbered_artwork_and_traits_for_nfts() {
        let seed = Address::from([3; 32]);
        let accounts = InscriptionAccounts::new(Address::from([6; 32]));
        let fixture = AssetFixture::nft(seed, &accounts, "devnet").unwrap();
        let json: serde_json::Value = serde_json::from_slice(&fixture.json).unwrap();
        assert_eq!(fixture.name, "Reed #772");
        assert_eq!(json["name"], fixture.name);
        assert_eq!(json["symbol"], "REED");
        assert_eq!(json["attributes"][0]["value"], "Reed");
        assert_eq!(json["attributes"][1]["value"], "#818181");
        assert_eq!(json["attributes"][2]["value"], "Rare");
        assert_eq!(json["attributes"][3]["value"], 4);
        assert_eq!(json["properties"]["files"][0]["uri"], json["image"]);
        assert_eq!(json["properties"]["files"][0]["type"], "image/png");
    }

    #[test]
    fn links_the_token_metadata_to_matching_json_and_a_decodable_logo() {
        let mint = Address::from([3; 32]);
        let accounts = InscriptionAccounts::new(Address::from([6; 32]));
        let fixture = AssetFixture::fungible(mint, &accounts, "devnet").unwrap();
        assert_eq!(
            fixture.uri,
            format!("https://igw.metaplex.com/devnet/{}", accounts.data)
        );
        let json: serde_json::Value = serde_json::from_slice(&fixture.json).unwrap();
        assert_eq!(json["name"], fixture.name);
        assert_eq!(json["symbol"], fixture.symbol);
        assert!(json["description"].as_str().is_some_and(|s| !s.is_empty()));
        assert_eq!(json["image"], accounts.image.to_string());

        let mut decoder = png::Decoder::new(Cursor::new(&fixture.png))
            .read_info()
            .unwrap();
        let mut pixels = vec![0; decoder.output_buffer_size().unwrap()];
        let info = decoder.next_frame(&mut pixels).unwrap();
        assert_eq!((info.width, info.height), (8, 8));
        assert_eq!(pixels, [0x33, 0x33, 0xcc, 0xcc, 0x33, 0x33, 0xcc, 0xcc]);
        let other = AssetFixture::fungible(Address::from([20; 32]), &accounts, "devnet").unwrap();
        assert_ne!(fixture.png, other.png);
    }
}
