use super::{MnemonicGeneratorError, MnemonicWordCount};
use zeroize::Zeroizing;

#[flutter_rust_bridge::frb(opaque)]
pub struct MnemonicEntropy(Zeroizing<Vec<u8>>);

impl TryFrom<Vec<u8>> for MnemonicEntropy {
    type Error = MnemonicGeneratorError;

    fn try_from(bytes: Vec<u8>) -> Result<Self, Self::Error> {
        let bytes = Zeroizing::new(bytes);
        match bytes.len() {
            16 | 20 | 24 | 28 | 32 => Ok(Self(bytes)),
            actual_bytes => Err(MnemonicGeneratorError { actual_bytes }),
        }
    }
}

impl MnemonicEntropy {
    // Own the zeroizing buffer before the caller writes any entropy to it.
    #[flutter_rust_bridge::frb(ignore)]
    pub(crate) fn try_fill<E>(
        word_count: MnemonicWordCount,
        fill: impl FnOnce(&mut [u8]) -> Result<(), E>,
    ) -> Result<Self, E> {
        let length = match word_count {
            MnemonicWordCount::Words12 => 16,
            MnemonicWordCount::Words15 => 20,
            MnemonicWordCount::Words18 => 24,
            MnemonicWordCount::Words21 => 28,
            MnemonicWordCount::Words24 => 32,
        };
        let mut bytes = Zeroizing::new(vec![0; length]);
        fill(&mut bytes)?;
        Ok(Self(bytes))
    }

    #[flutter_rust_bridge::frb(sync)]
    pub fn new(bytes: Vec<u8>) -> Result<Self, MnemonicGeneratorError> {
        bytes.try_into()
    }

    #[flutter_rust_bridge::frb(ignore)]
    pub fn value(&self) -> &[u8] {
        &self.0
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn accepts_only_supported_entropy_sizes() {
        for size in 0..=36 {
            let entropy = MnemonicEntropy::try_from(vec![0; size]);
            if [16, 20, 24, 28, 32].contains(&size) {
                assert_eq!(entropy.unwrap().value().len(), size);
            } else {
                assert!(
                    matches!(entropy, Err(MnemonicGeneratorError { actual_bytes }) if actual_bytes == size)
                );
            }
        }
    }
}
