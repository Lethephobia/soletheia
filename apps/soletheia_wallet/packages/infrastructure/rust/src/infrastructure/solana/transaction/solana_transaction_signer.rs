use crate::application::{
    account::AccountAddress,
    storage::KeypairStore,
    transaction::{
        SignableTransaction, SignedTransaction, TransactionSigner, TransactionSignerError,
        TransactionSigningResult,
    },
};
use solana_keypair::{Keypair, Signature, Signer};
use solana_message::{v1, VersionedMessage};
use solana_transaction::versioned::VersionedTransaction;

pub struct SolanaTransactionSigner<S> {
    keypair_store: S,
}

impl<S> SolanaTransactionSigner<S> {
    pub fn new(keypair_store: S) -> Self {
        Self { keypair_store }
    }
}

impl<S: KeypairStore> TransactionSigner for SolanaTransactionSigner<S> {
    fn sign(
        &self,
        transaction: &SignableTransaction,
        signers: &[AccountAddress],
    ) -> Result<TransactionSigningResult, TransactionSignerError> {
        let bytes = transaction.value();
        if bytes.len() > v1::MAX_TRANSACTION_SIZE {
            return Err(TransactionSignerError::InvalidTransaction);
        }
        let mut decoded: VersionedTransaction = wincode::deserialize_exact(bytes)
            .map_err(|_| TransactionSignerError::InvalidTransaction)?;
        let VersionedMessage::V1(message) = &decoded.message else {
            return Err(TransactionSignerError::InvalidTransaction);
        };
        decoded
            .sanitize()
            .map_err(|_| TransactionSignerError::InvalidTransaction)?;
        if message.instructions.is_empty() {
            return Err(TransactionSignerError::InvalidTransaction);
        }
        if signers.is_empty() || signers.len() > decoded.signatures.len() {
            return Err(TransactionSignerError::SignerMismatch);
        }

        let message_bytes = wincode::serialize(&decoded.message)
            .map_err(|error| TransactionSignerError::SigningFailed(Box::new(error)))?;
        // In v1 the signed message precedes the signature slots.
        if !bytes.starts_with(&message_bytes) {
            return Err(TransactionSignerError::InvalidTransaction);
        }
        // Validate every existing signature and the entire request before key access.
        let mut pending = Vec::with_capacity(signers.len());
        for (key, signature) in message.account_keys.iter().zip(&mut decoded.signatures) {
            let address = AccountAddress::new(key.to_bytes());
            if *signature != Signature::default() {
                if !signature.verify(address.value(), &message_bytes) {
                    return Err(TransactionSignerError::InvalidSignature);
                }
                if signers.contains(&address) {
                    return Err(TransactionSignerError::AlreadySigned);
                }
            } else if signers.contains(&address) {
                pending.push((address, signature));
            }
        }
        // Sanitized signer keys are unique, so this also rejects duplicate requests.
        if pending.len() != signers.len() {
            return Err(TransactionSignerError::SignerMismatch);
        }
        for (address, signature) in pending {
            let stored = self.keypair_store.load(address)?;
            let keypair = Keypair::new_from_array(*stored.private_key().value());
            if stored.address() != address || keypair.pubkey().to_bytes() != *address.value() {
                return Err(TransactionSignerError::KeypairMismatch);
            }
            *signature = keypair
                .try_sign_message(&message_bytes)
                .map_err(|error| TransactionSignerError::SigningFailed(Box::new(error)))?;
        }

        let bytes = wincode::serialize(&decoded)
            .map_err(|error| TransactionSignerError::SigningFailed(Box::new(error)))?;
        if decoded.signatures.contains(&Signature::default()) {
            Ok(TransactionSigningResult::Signable(
                SignableTransaction::new(bytes),
            ))
        } else {
            Ok(TransactionSigningResult::Signed(SignedTransaction::new(
                bytes,
            )))
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::application::{
        keypair::{PrivateKey, WalletAccountKeypair},
        storage::{KeypairStoreError, KeypairStoreLoadError},
        token::Lamports,
        transaction::{
            Blockhash, InstructionDraft, TransactionBuilder, TransactionConfig, TransactionDraft,
        },
    };
    use crate::infrastructure::solana::transaction::SolanaTransactionBuilder;
    use std::cell::RefCell;

    struct TestStore<F>(F);

    impl<F> KeypairStore for TestStore<F>
    where
        F: Fn(AccountAddress) -> Result<WalletAccountKeypair, KeypairStoreLoadError>,
    {
        fn load(
            &self,
            address: AccountAddress,
        ) -> Result<WalletAccountKeypair, KeypairStoreLoadError> {
            (self.0)(address)
        }

        fn save(&self, _: &WalletAccountKeypair) -> Result<(), KeypairStoreError> {
            unreachable!()
        }

        fn delete(&self, _: AccountAddress) -> Result<(), KeypairStoreError> {
            unreachable!()
        }
    }

    fn transfer(fee_payer: AccountAddress, source: AccountAddress) -> SignableTransaction {
        SolanaTransactionBuilder
            .build(
                &TransactionDraft {
                    fee_payer,
                    instructions: vec![InstructionDraft::TransferSol {
                        source,
                        destination: AccountAddress::new([9; 32]),
                        amount: Lamports::new(1234),
                    }],
                },
                Blockhash::new([7; 32]),
                TransactionConfig::for_simulation(),
            )
            .unwrap()
            .transaction
    }

    #[test]
    fn signs_the_original_v1_message_including_its_version_byte() {
        let key = Keypair::new_from_array([1; 32]);
        let payer = AccountAddress::new(key.pubkey().to_bytes());
        let unsigned = transfer(payer, payer);
        let signer = SolanaTransactionSigner::new(TestStore(|address| {
            assert_eq!(address, payer);
            Ok(WalletAccountKeypair::new(
                address,
                PrivateKey::new(*key.secret_bytes()),
            ))
        }));
        let TransactionSigningResult::Signed(signed) = signer.sign(&unsigned, &[payer]).unwrap()
        else {
            panic!("the only required signature should complete the transaction");
        };
        let decoded: VersionedTransaction = wincode::deserialize_exact(signed.value()).unwrap();
        decoded.sanitize().unwrap();
        assert_eq!(decoded.signatures.len(), 1);
        let message = &unsigned.value()[..unsigned.value().len() - v1::SIGNATURE_SIZE];
        assert_eq!(message[0], v1::V1_PREFIX);
        assert_eq!(decoded.message.serialize(), message);
        assert!(decoded.signatures[0].verify(payer.value(), message));
        assert!(!decoded.signatures[0].verify(payer.value(), &message[1..]));
        assert_eq!(signed.value().len(), unsigned.value().len());
    }

    #[test]
    fn fills_each_signature_in_message_order_even_when_authorized_in_reverse() {
        let payer_key = Keypair::new_from_array([1; 32]);
        let sender_key = Keypair::new_from_array([2; 32]);
        let payer = AccountAddress::new(payer_key.pubkey().to_bytes());
        let sender = AccountAddress::new(sender_key.pubkey().to_bytes());
        let unsigned = transfer(payer, sender);
        let loads = RefCell::new(Vec::new());
        let signer = SolanaTransactionSigner::new(TestStore(|address| {
            loads.borrow_mut().push(address);
            let key = if address == payer {
                &payer_key
            } else {
                &sender_key
            };
            Ok(WalletAccountKeypair::new(
                address,
                PrivateKey::new(*key.secret_bytes()),
            ))
        }));
        let TransactionSigningResult::Signed(signed) =
            signer.sign(&unsigned, &[sender, payer]).unwrap()
        else {
            panic!("both signatures should complete the transaction");
        };
        assert_eq!(loads.into_inner(), [payer, sender]);
        let decoded: VersionedTransaction = wincode::deserialize_exact(signed.value()).unwrap();
        let original: VersionedTransaction = wincode::deserialize_exact(unsigned.value()).unwrap();
        assert_eq!(decoded.message, original.message);
        assert_eq!(decoded.signatures.len(), 2);
        let message = original.message.serialize();
        assert!(decoded.signatures[0].verify(payer.value(), &message));
        assert!(decoded.signatures[1].verify(sender.value(), &message));
    }

    #[test]
    fn independent_signers_can_complete_the_same_transaction_in_either_order() {
        let payer_key = Keypair::new_from_array([1; 32]);
        let sender_key = Keypair::new_from_array([2; 32]);
        let payer = AccountAddress::new(payer_key.pubkey().to_bytes());
        let sender = AccountAddress::new(sender_key.pubkey().to_bytes());
        let unsigned = transfer(payer, sender);
        let original: VersionedTransaction = wincode::deserialize_exact(unsigned.value()).unwrap();
        let message = original.message.serialize();

        for (first, second) in [(0, 1), (1, 0)] {
            let addresses = [payer, sender];
            let keys = [&payer_key, &sender_key];
            let signer = |index: usize| {
                let address = addresses[index];
                let key = keys[index];
                SolanaTransactionSigner::new(TestStore(move |requested| {
                    assert_eq!(requested, address);
                    Ok(WalletAccountKeypair::new(
                        address,
                        PrivateKey::new(*key.secret_bytes()),
                    ))
                }))
            };

            let TransactionSigningResult::Signable(partial) =
                signer(first).sign(&unsigned, &[addresses[first]]).unwrap()
            else {
                panic!("one signature is still missing");
            };
            let intermediate: VersionedTransaction =
                wincode::deserialize_exact(partial.value()).unwrap();
            assert_eq!(intermediate.message, original.message);
            assert_eq!(
                intermediate.signatures[first],
                keys[first].sign_message(&message)
            );
            assert_eq!(intermediate.signatures[second], Signature::default());

            let TransactionSigningResult::Signed(signed) =
                signer(second).sign(&partial, &[addresses[second]]).unwrap()
            else {
                panic!("all required signatures are present");
            };
            let complete: VersionedTransaction =
                wincode::deserialize_exact(signed.value()).unwrap();
            assert_eq!(complete.message, original.message);
            assert_eq!(complete.signatures[first], intermediate.signatures[first]);
            assert_eq!(
                complete.signatures[second],
                keys[second].sign_message(&message)
            );
        }
    }

    #[test]
    fn rejects_invalid_or_repeated_external_signatures_before_key_access() {
        let sender_key = Keypair::new_from_array([2; 32]);
        let payer = AccountAddress::new([1; 32]);
        let sender = AccountAddress::new(sender_key.pubkey().to_bytes());
        let unsigned = transfer(payer, sender);
        let mut external: VersionedTransaction =
            wincode::deserialize_exact(unsigned.value()).unwrap();
        external.signatures[1] = sender_key.sign_message(&external.message.serialize());
        let partial = SignableTransaction::new(wincode::serialize(&external).unwrap());
        let signer = SolanaTransactionSigner::new(TestStore(|_| panic!("unexpected key access")));
        assert!(matches!(
            signer.sign(&partial, &[payer, sender]),
            Err(TransactionSignerError::AlreadySigned)
        ));

        // A signature for a different blockhash must never be carried forward.
        let VersionedMessage::V1(message) = &mut external.message else {
            unreachable!()
        };
        message.lifetime_specifier = solana_hash::Hash::new_from_array([8; 32]);
        let changed = SignableTransaction::new(wincode::serialize(&external).unwrap());
        assert!(matches!(
            signer.sign(&changed, &[payer]),
            Err(TransactionSignerError::InvalidSignature)
        ));
    }

    #[test]
    fn rejects_empty_extra_duplicate_and_unrelated_signers_before_key_access() {
        let payer = AccountAddress::new([1; 32]);
        let sender = AccountAddress::new([2; 32]);
        let other = AccountAddress::new([3; 32]);
        let unsigned = transfer(payer, sender);
        let signer = SolanaTransactionSigner::new(TestStore(|_| panic!("unexpected key access")));
        for signers in [
            vec![],
            vec![AccountAddress::new([9; 32])],
            vec![payer, sender, other],
            vec![payer, payer],
            vec![payer, other],
        ] {
            assert!(matches!(
                signer.sign(&unsigned, &signers),
                Err(TransactionSignerError::SignerMismatch)
            ));
        }
    }

    #[test]
    fn rejects_malformed_and_non_v1_transactions_before_key_access() {
        let payer = AccountAddress::new([1; 32]);
        let sender = AccountAddress::new([2; 32]);
        let unsigned = transfer(payer, sender);
        let bytes = unsigned.value();
        let mut invalid: VersionedTransaction = wincode::deserialize_exact(bytes).unwrap();
        let VersionedMessage::V1(message) = &mut invalid.message else {
            unreachable!()
        };
        message.account_keys[1] = message.account_keys[0];
        let signer = SolanaTransactionSigner::new(TestStore(|_| panic!("unexpected key access")));
        for malformed in [
            Vec::new(),
            vec![0; v1::MAX_TRANSACTION_SIZE + 1],
            bytes[..bytes.len() - 1].to_vec(),
            [bytes, &[0]].concat(),
            wincode::serialize(&VersionedTransaction::default()).unwrap(),
            wincode::serialize(&invalid).unwrap(),
        ] {
            assert!(matches!(
                signer.sign(&SignableTransaction::new(malformed), &[payer, sender]),
                Err(TransactionSignerError::InvalidTransaction)
            ));
        }
    }

    #[test]
    fn preserves_store_errors_without_committing_any_requested_signature() {
        let payer_key = Keypair::new_from_array([1; 32]);
        let payer = AccountAddress::new(payer_key.pubkey().to_bytes());
        let sender = AccountAddress::new([2; 32]);
        let unsigned = transfer(payer, sender);
        let original = unsigned.clone();
        let signer = SolanaTransactionSigner::new(TestStore(|address| {
            if address == payer {
                return Ok(WalletAccountKeypair::new(
                    payer,
                    PrivateKey::new(*payer_key.secret_bytes()),
                ));
            }
            Err(KeypairStoreLoadError::Canceled)
        }));
        assert!(matches!(
            signer.sign(&unsigned, &[payer, sender]),
            Err(TransactionSignerError::KeypairLoad(
                KeypairStoreLoadError::Canceled
            ))
        ));
        assert_eq!(unsigned, original);

        let signer =
            SolanaTransactionSigner::new(TestStore(|_| Err(KeypairStoreLoadError::NotFound)));
        assert!(matches!(
            signer.sign(&unsigned, &[payer, sender]),
            Err(TransactionSignerError::KeypairLoad(
                KeypairStoreLoadError::NotFound
            ))
        ));
    }

    #[test]
    fn rejects_a_stored_secret_that_does_not_match_the_requested_address() {
        let payer = AccountAddress::new(Keypair::new_from_array([1; 32]).pubkey().to_bytes());
        let signer = SolanaTransactionSigner::new(TestStore(|address| {
            Ok(WalletAccountKeypair::new(address, PrivateKey::new([2; 32])))
        }));
        assert!(matches!(
            signer.sign(&transfer(payer, payer), &[payer]),
            Err(TransactionSignerError::KeypairMismatch)
        ));
    }
}
