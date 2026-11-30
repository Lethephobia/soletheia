use std::{
    hint::black_box,
    time::{Duration, Instant},
};

use crate::{
    application::{
        keypair::{DerivationPath, KeypairDeriver},
        mnemonic::{
            MnemonicEntropyGenerator, MnemonicGenerator, MnemonicPassphrase, MnemonicWordCount,
            MnemonicWordlist,
        },
        vanity::VanityAddressPattern,
    },
    infrastructure::{
        bip39::mnemonic::Bip39MnemonicGenerator,
        getrandom::mnemonic::GetrandomMnemonicEntropyGenerator,
        solana::keypair::SolanaKeypairDeriver,
    },
};

/// Samples the default derivation on this device without persisting any candidate.
pub fn measure_vanity_search_rate() -> Option<f64> {
    let path: DerivationPath = "m/44'/501'/0'/0'".parse().ok()?;
    let passphrase = MnemonicPassphrase::default();
    let pattern = VanityAddressPattern::new("So".into(), String::new()).ok()?;
    let start = Instant::now();
    let mut attempts = 0;
    loop {
        let entropy = GetrandomMnemonicEntropyGenerator
            .generate(MnemonicWordCount::Words12)
            .ok()?;
        let mnemonic = Bip39MnemonicGenerator
            .generate(MnemonicWordlist::English, &entropy)
            .ok()?;
        let keypair = SolanaKeypairDeriver
            .derive(&mnemonic, &passphrase, &path)
            .ok()?;
        black_box(pattern.matches(keypair.address()));
        attempts += 1;
        let elapsed = start.elapsed();
        if attempts >= 3 && elapsed >= Duration::from_millis(200) {
            return Some(f64::from(attempts) / elapsed.as_secs_f64());
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn measures_a_positive_finite_rate() {
        assert!(measure_vanity_search_rate().is_some_and(|rate| rate.is_finite() && rate > 0.0));
    }
}
