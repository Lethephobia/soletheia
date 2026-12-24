use crate::application::{
    account::AccountAddress,
    token::TokenProgram,
    transaction::{
        Blockhash, BuiltTransaction, InstructionDraft, SignableTransaction, TransactionAccount,
        TransactionBuilder, TransactionBuilderError, TransactionConfig, TransactionDraft,
    },
};
use solana_address::Address;
use solana_hash::Hash;
use solana_instruction::{AccountMeta, Instruction};
use solana_message::{v1, VersionedMessage};
use solana_system_interface::{instruction::transfer, program as system_program};
use solana_transaction::versioned::VersionedTransaction;
use spl_associated_token_account_interface::instruction::create_associated_token_account_idempotent;
use spl_memo_interface::{instruction::build_memo, v3 as memo_program};
use spl_token_interface::instruction::{burn_checked, close_account, transfer_checked};
use std::collections::HashSet;

pub struct SolanaTransactionBuilder;

impl SolanaTransactionBuilder {
    fn config(config: TransactionConfig) -> Result<v1::TransactionConfig, TransactionBuilderError> {
        let compute_unit_limit = config.compute_unit_limit.value();
        let loaded_accounts_data_size_limit = config.loaded_accounts_data_size_limit.value();
        if !(1..=TransactionConfig::MAX_COMPUTE_UNIT_LIMIT.value()).contains(&compute_unit_limit) {
            return Err(TransactionBuilderError::InvalidComputeUnitLimit);
        }
        if !(1..=TransactionConfig::MAX_LOADED_ACCOUNTS_DATA_SIZE_LIMIT.value())
            .contains(&loaded_accounts_data_size_limit)
        {
            return Err(TransactionBuilderError::InvalidLoadedAccountsDataSizeLimit);
        }

        Ok(v1::TransactionConfig {
            compute_unit_limit: Some(compute_unit_limit),
            loaded_accounts_data_size_limit: Some(loaded_accounts_data_size_limit),
            heap_size: config.heap_size.map(|size| size.value()),
            priority_fee: config.priority_fee.map(|fee| fee.value()),
        })
    }

    fn instruction(draft: &InstructionDraft) -> Result<Instruction, TransactionBuilderError> {
        match *draft {
            InstructionDraft::Memo { ref memo } => {
                Ok(build_memo(&memo_program::ID, memo.value().as_bytes(), &[]))
            }
            InstructionDraft::TransferSol {
                source,
                destination,
                amount,
            } => Ok(transfer(
                &Address::from(*source.value()),
                &Address::from(*destination.value()),
                amount.value(),
            )),
            InstructionDraft::MplCoreTransferV1 {
                asset,
                collection,
                payer,
                authority,
                new_owner,
            } => {
                const PROGRAM_ID: Address =
                    Address::from_str_const("CoREENxT6tW1HoK8ypY1SxRMZTcVPm7R94rH4PZNhX7d");
                // Kinobi uses the program ID for absent optional accounts, including logWrapper.
                let collection = collection
                    .map(|address| Address::from(*address.value()))
                    .unwrap_or(PROGRAM_ID);
                Ok(Instruction {
                    program_id: PROGRAM_ID,
                    accounts: vec![
                        AccountMeta::new(Address::from(*asset.value().value()), false),
                        AccountMeta::new_readonly(collection, false),
                        AccountMeta::new(Address::from(*payer.value()), true),
                        AccountMeta::new_readonly(Address::from(*authority.value()), true),
                        AccountMeta::new_readonly(Address::from(*new_owner.value()), false),
                        AccountMeta::new_readonly(system_program::ID, false),
                        AccountMeta::new_readonly(PROGRAM_ID, false),
                    ],
                    // MPL Core TransferV1 discriminator and Borsh None for compression_proof.
                    data: vec![14, 0],
                })
            }
            InstructionDraft::TransferChecked {
                token_program,
                source,
                mint,
                destination,
                authority,
                amount,
                decimals,
            } => {
                // The SPL helper checks the original ID. Both programs share this layout.
                let mut instruction = transfer_checked(
                    &Address::from(*TokenProgram::Original.address().value()),
                    &Address::from(*source.value().value()),
                    &Address::from(*mint.value().value()),
                    &Address::from(*destination.value().value()),
                    &Address::from(*authority.value()),
                    &[],
                    amount.value(),
                    decimals.value(),
                )
                .map_err(|error| TransactionBuilderError::BuildFailed(Box::new(error)))?;
                instruction.program_id = Address::from(*token_program.address().value());
                Ok(instruction)
            }
            InstructionDraft::BurnChecked {
                token_program,
                account,
                mint,
                authority,
                amount,
                decimals,
            } => {
                let mut instruction = burn_checked(
                    &Address::from(*TokenProgram::Original.address().value()),
                    &Address::from(*account.value().value()),
                    &Address::from(*mint.value().value()),
                    &Address::from(*authority.value()),
                    &[],
                    amount.value(),
                    decimals.value(),
                )
                .map_err(|error| TransactionBuilderError::BuildFailed(Box::new(error)))?;
                instruction.program_id = Address::from(*token_program.address().value());
                Ok(instruction)
            }
            InstructionDraft::CloseAccount {
                token_program,
                account,
                destination,
                owner,
            } => {
                let mut instruction = close_account(
                    &Address::from(*TokenProgram::Original.address().value()),
                    &Address::from(*account.value().value()),
                    &Address::from(*destination.value()),
                    &Address::from(*owner.value()),
                    &[],
                )
                .map_err(|error| TransactionBuilderError::BuildFailed(Box::new(error)))?;
                instruction.program_id = Address::from(*token_program.address().value());
                Ok(instruction)
            }
            InstructionDraft::CreateIdempotent {
                funder,
                wallet,
                token_program,
                mint,
            } => Ok(create_associated_token_account_idempotent(
                &Address::from(*funder.value()),
                &Address::from(*wallet.value()),
                &Address::from(*mint.value().value()),
                &Address::from(*token_program.address().value()),
            )),
        }
    }

    fn serialize(message: v1::Message) -> Result<SignableTransaction, TransactionBuilderError> {
        let signature_count = usize::from(message.header.num_required_signatures);
        let transaction = VersionedTransaction {
            signatures: vec![Default::default(); signature_count],
            message: VersionedMessage::V1(message),
        };
        transaction
            .sanitize()
            .map_err(|error| TransactionBuilderError::BuildFailed(Box::new(error)))?;
        let bytes = wincode::serialize(&transaction)
            .map_err(|error| TransactionBuilderError::BuildFailed(Box::new(error)))?;
        if bytes.len() > v1::MAX_TRANSACTION_SIZE {
            return Err(TransactionBuilderError::TransactionTooLarge {
                size: bytes.len(),
                maximum: v1::MAX_TRANSACTION_SIZE,
            });
        }
        Ok(SignableTransaction::new(bytes))
    }
}

impl TransactionBuilder for SolanaTransactionBuilder {
    fn build(
        &self,
        draft: &TransactionDraft,
        recent_blockhash: Blockhash,
        config: TransactionConfig,
    ) -> Result<BuiltTransaction, TransactionBuilderError> {
        if draft.instructions.is_empty() {
            return Err(TransactionBuilderError::NoInstructions);
        }
        let config = Self::config(config)?;
        let instructions = draft
            .instructions
            .iter()
            .map(Self::instruction)
            .collect::<Result<Vec<_>, _>>()?;
        let message = v1::Message::try_compile_with_config(
            &Address::from(*draft.fee_payer.value()),
            &instructions,
            Hash::new_from_array(recent_blockhash.value()),
            config,
        )
        .map_err(|error| TransactionBuilderError::BuildFailed(Box::new(error)))?;
        let accounts = message
            .account_keys
            .iter()
            .enumerate()
            .map(|(index, key)| TransactionAccount {
                pubkey: AccountAddress::new(key.to_bytes()),
                signer: message.is_signer(index),
                writable: message
                    .is_maybe_writable_with_reserved_addresses(index, None::<&HashSet<Address>>),
            })
            .collect();
        Ok(BuiltTransaction {
            transaction: Self::serialize(message)?,
            accounts,
        })
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::application::nft::NftAssetId;
    use crate::application::token::{
        Lamports, MintAccountAddress, TokenAccountAddress, TokenAmount, TokenDecimals,
    };
    use crate::application::transaction::{ComputeUnits, TransactionByteSize, TransactionMemo};
    use solana_system_interface::instruction::SystemInstruction;
    use spl_associated_token_account_interface::{
        address::get_associated_token_address_with_program_id, program as associated_token_program,
    };
    use spl_token_interface::instruction::TokenInstruction;

    #[test]
    fn matches_mpl_core_transfer_v1_with_and_without_a_collection() {
        // Reference: mpl-core 0.12.1 TransferV1, system_program set and no log_wrapper.
        let program = Address::from_str_const("CoREENxT6tW1HoK8ypY1SxRMZTcVPm7R94rH4PZNhX7d");
        for collection in [None, Some(AccountAddress::new([2; 32]))] {
            let instruction =
                SolanaTransactionBuilder::instruction(&InstructionDraft::MplCoreTransferV1 {
                    asset: NftAssetId::new(AccountAddress::new([1; 32])),
                    collection,
                    payer: AccountAddress::new([3; 32]),
                    authority: AccountAddress::new([4; 32]),
                    new_owner: AccountAddress::new([5; 32]),
                })
                .unwrap();
            assert_eq!(instruction.program_id, program);
            assert_eq!(instruction.data, [14, 0]);
            let group = if collection.is_some() {
                [2; 32]
            } else {
                program.to_bytes()
            };
            assert_eq!(
                instruction
                    .accounts
                    .iter()
                    .map(|meta| (meta.pubkey.to_bytes(), meta.is_signer, meta.is_writable))
                    .collect::<Vec<_>>(),
                [
                    ([1; 32], false, true),
                    (group, false, false),
                    ([3; 32], true, true),
                    ([4; 32], true, false),
                    ([5; 32], false, false),
                    ([0; 32], false, false),
                    (program.to_bytes(), false, false),
                ]
            );
        }
    }

    #[test]
    fn compiles_core_transfer_with_a_single_payer_and_owner_signature() {
        let owner = AccountAddress::new([3; 32]);
        let draft = TransactionDraft {
            fee_payer: owner,
            instructions: vec![
                InstructionDraft::Memo {
                    memo: TransactionMemo {
                        value: "Gift".to_string(),
                    },
                },
                InstructionDraft::MplCoreTransferV1 {
                    asset: NftAssetId::new(AccountAddress::new([1; 32])),
                    collection: None,
                    payer: owner,
                    authority: owner,
                    new_owner: AccountAddress::new([5; 32]),
                },
            ],
        };
        let built = SolanaTransactionBuilder
            .build(
                &draft,
                Blockhash::new([9; 32]),
                TransactionConfig::for_simulation(),
            )
            .unwrap();
        let transaction: VersionedTransaction =
            wincode::deserialize(built.transaction.value()).unwrap();
        let VersionedMessage::V1(message) = transaction.message else {
            panic!("expected a v1 transaction");
        };
        assert_eq!(transaction.signatures.len(), 1);
        assert_eq!(message.instructions.len(), 2);
        let transfer = &message.instructions[1];
        assert_eq!(transfer.data, [14, 0]);
        assert_eq!(transfer.accounts.len(), 7);
        assert_eq!(transfer.accounts[1], transfer.program_id_index);
        assert_eq!(transfer.accounts[2], 0);
        assert_eq!(transfer.accounts[3], 0);
        assert_eq!(transfer.accounts[6], transfer.program_id_index);
    }

    #[test]
    fn burns_checked_amounts_with_the_owner_for_both_programs() {
        for token_program in [TokenProgram::Original, TokenProgram::Token2022] {
            let instruction =
                SolanaTransactionBuilder::instruction(&InstructionDraft::BurnChecked {
                    token_program,
                    account: TokenAccountAddress::new(AccountAddress::new([1; 32])),
                    mint: MintAccountAddress::new(AccountAddress::new([2; 32])),
                    authority: AccountAddress::new([3; 32]),
                    amount: TokenAmount::new(u64::MAX),
                    decimals: TokenDecimals::new(6),
                })
                .unwrap();
            assert_eq!(
                instruction.program_id,
                Address::from(*token_program.address().value())
            );
            assert_eq!(
                TokenInstruction::unpack(&instruction.data).unwrap(),
                TokenInstruction::BurnChecked {
                    amount: u64::MAX,
                    decimals: 6
                }
            );
            assert_eq!(
                instruction
                    .accounts
                    .iter()
                    .map(|meta| (meta.pubkey.to_bytes(), meta.is_signer, meta.is_writable))
                    .collect::<Vec<_>>(),
                [
                    ([1; 32], false, true),
                    ([2; 32], false, true),
                    ([3; 32], true, false)
                ]
            );
        }
    }

    #[test]
    fn closes_a_token_account_with_a_distinct_signer_for_both_programs() {
        let account = TokenAccountAddress::new(AccountAddress::new([1; 32]));
        let destination = AccountAddress::new([2; 32]);
        let owner = AccountAddress::new([3; 32]);
        for token_program in [TokenProgram::Original, TokenProgram::Token2022] {
            let instruction =
                SolanaTransactionBuilder::instruction(&InstructionDraft::CloseAccount {
                    token_program,
                    account,
                    destination,
                    owner,
                })
                .unwrap();
            assert_eq!(
                instruction.program_id,
                Address::from(*token_program.address().value())
            );
            assert_eq!(instruction.data, [9]);
            assert_eq!(
                instruction
                    .accounts
                    .iter()
                    .map(|meta| (meta.pubkey.to_bytes(), meta.is_signer, meta.is_writable))
                    .collect::<Vec<_>>(),
                [
                    (*account.value().value(), false, true),
                    (*destination.value(), false, true),
                    (*owner.value(), true, false),
                ]
            );
        }
    }

    #[test]
    fn preserves_utf8_memos_in_order_without_adding_signers() {
        let fee_payer = AccountAddress::new([1; 32]);
        let texts = ["  支払い 🧾\n#123  ", "second"];
        let draft = TransactionDraft {
            fee_payer,
            instructions: texts
                .iter()
                .map(|text| InstructionDraft::Memo {
                    memo: TransactionMemo {
                        value: text.to_string(),
                    },
                })
                .collect(),
        };
        let built = SolanaTransactionBuilder
            .build(
                &draft,
                Blockhash::new([9; 32]),
                TransactionConfig::for_simulation(),
            )
            .unwrap();
        let transaction: VersionedTransaction =
            wincode::deserialize(built.transaction.value()).unwrap();
        let VersionedMessage::V1(message) = transaction.message else {
            panic!("expected a v1 transaction");
        };
        assert_eq!(message.header.num_required_signatures, 1);
        assert_eq!(message.account_keys.len(), 2);
        assert_eq!(message.instructions.len(), texts.len());
        for (instruction, text) in message.instructions.iter().zip(texts) {
            assert_eq!(
                message.account_keys[usize::from(instruction.program_id_index)],
                memo_program::ID
            );
            assert!(instruction.accounts.is_empty());
            assert_eq!(instruction.data, text.as_bytes());
        }
    }

    #[test]
    fn compiles_ordered_transfers_and_idempotent_ata_creation_for_both_token_programs() {
        let fee_payer = AccountAddress::new([1; 32]);
        let sol_source = AccountAddress::new([2; 32]);
        let authority = AccountAddress::new([3; 32]);
        let wallet = AccountAddress::new([4; 32]);
        let mint = AccountAddress::new([5; 32]);
        let source = AccountAddress::new([6; 32]);
        let blockhash = [9; 32];
        let token_amount = 9_007_199_254_740_993;
        let lamports = 1_000_000_007;
        for (token_program, program_id) in [
            (
                TokenProgram::Original,
                "TokenkegQfeZyiNwAJbNbGKPFXCWuBvf9Ss623VQ5DA",
            ),
            (
                TokenProgram::Token2022,
                "TokenzQdBNbLqP5VEhdkAS6EPFLC1PHnBqCXEpPxuEb",
            ),
        ] {
            let program_id: Address = program_id.parse().unwrap();
            let destination = get_associated_token_address_with_program_id(
                &Address::from(*wallet.value()),
                &Address::from(*mint.value()),
                &program_id,
            );
            let draft = TransactionDraft {
                fee_payer,
                instructions: vec![
                    InstructionDraft::CreateIdempotent {
                        funder: fee_payer,
                        wallet,
                        token_program,
                        mint: MintAccountAddress::new(mint),
                    },
                    InstructionDraft::TransferChecked {
                        token_program,
                        source: TokenAccountAddress::new(source),
                        mint: MintAccountAddress::new(mint),
                        destination: TokenAccountAddress::new(AccountAddress::new(
                            destination.to_bytes(),
                        )),
                        authority,
                        amount: TokenAmount::new(token_amount),
                        decimals: TokenDecimals::new(6),
                    },
                    InstructionDraft::TransferSol {
                        source: sol_source,
                        destination: wallet,
                        amount: Lamports::new(lamports),
                    },
                ],
            };
            let unsigned = SolanaTransactionBuilder
                .build(
                    &draft,
                    Blockhash::new(blockhash),
                    TransactionConfig::for_simulation(),
                )
                .unwrap();
            assert_eq!(unsigned.transaction.value()[0], v1::V1_PREFIX);
            let transaction: VersionedTransaction =
                wincode::deserialize(unsigned.transaction.value()).unwrap();
            transaction.sanitize().unwrap();
            let VersionedMessage::V1(message) = transaction.message else {
                panic!("expected a v1 message");
            };
            assert!(unsigned
                .accounts
                .iter()
                .map(|account| account.pubkey.value())
                .eq(message.account_keys.iter().map(Address::as_array)));
            assert_eq!(message.lifetime_specifier.to_bytes(), blockhash);
            assert_eq!(message.config.compute_unit_limit, Some(1_400_000));
            assert_eq!(
                message.config.loaded_accounts_data_size_limit,
                Some(64 * 1024 * 1024)
            );
            assert_eq!(message.config.priority_fee, None);
            assert_eq!(message.config.heap_size, None);
            assert_eq!(message.account_keys[0], Address::from(*fee_payer.value()));
            // Fee payer and SOL sender must be writable, token authority only signs.
            assert!(unsigned.accounts[0].signer && unsigned.accounts[0].writable);
            assert!(unsigned.accounts[1].signer && unsigned.accounts[1].writable);
            assert!(unsigned.accounts[2].signer && !unsigned.accounts[2].writable);
            assert!(unsigned.accounts[3..].iter().all(|account| !account.signer));
            assert_eq!(message.header.num_required_signatures, 3);
            assert_eq!(message.header.num_readonly_signed_accounts, 1);
            assert_eq!(message.account_keys[1], Address::from(*sol_source.value()));
            assert_eq!(message.account_keys[2], Address::from(*authority.value()));
            assert_eq!(transaction.signatures.len(), 3);
            assert!(transaction
                .signatures
                .iter()
                .all(|signature| signature.as_ref() == [0; 64]));
            let [create, checked, system] = message.instructions.as_slice() else {
                panic!("expected three instructions");
            };
            let keys = |indices: &[u8]| {
                indices
                    .iter()
                    .map(|&i| message.account_keys[usize::from(i)])
                    .collect::<Vec<_>>()
            };
            assert_eq!(
                create.program_id(&message.account_keys),
                &associated_token_program::ID
            );
            assert_eq!(create.data, [1]); // CreateIdempotent
            assert_eq!(
                keys(&create.accounts),
                [
                    Address::from(*fee_payer.value()),
                    destination,
                    Address::from(*wallet.value()),
                    Address::from(*mint.value()),
                    system_program::ID,
                    program_id
                ]
            );
            assert_eq!(checked.program_id(&message.account_keys), &program_id);
            assert_eq!(
                keys(&checked.accounts),
                [
                    Address::from(*source.value()),
                    Address::from(*mint.value()),
                    destination,
                    Address::from(*authority.value())
                ]
            );
            assert_eq!(
                TokenInstruction::unpack(&checked.data).unwrap(),
                TokenInstruction::TransferChecked {
                    amount: token_amount,
                    decimals: 6
                }
            );
            assert_eq!(
                system.program_id(&message.account_keys),
                &system_program::ID
            );
            assert_eq!(
                keys(&system.accounts),
                [
                    Address::from(*sol_source.value()),
                    Address::from(*wallet.value())
                ]
            );
            assert_eq!(
                wincode::deserialize::<SystemInstruction>(&system.data).unwrap(),
                SystemInstruction::Transfer { lamports }
            );
        }
    }

    fn transfer_draft() -> TransactionDraft {
        TransactionDraft {
            fee_payer: AccountAddress::new([1; 32]),
            instructions: vec![InstructionDraft::TransferSol {
                source: AccountAddress::new([1; 32]),
                destination: AccountAddress::new([2; 32]),
                amount: Lamports::new(1),
            }],
        }
    }

    #[test]
    fn rebuilds_the_same_draft_with_the_requested_v1_config() {
        let draft = transfer_draft();
        let blockhash = Blockhash::new([9; 32]);
        let config = TransactionConfig {
            compute_unit_limit: ComputeUnits::new(110_000),
            loaded_accounts_data_size_limit: TransactionByteSize::new(96 * 1024),
            heap_size: Some(TransactionByteSize::new(64 * 1024)),
            priority_fee: Some(Lamports::new(5_000)),
        };
        let build_message = |config| {
            let unsigned = SolanaTransactionBuilder
                .build(&draft, blockhash, config)
                .unwrap();
            let transaction: VersionedTransaction =
                wincode::deserialize(unsigned.transaction.value()).unwrap();
            let VersionedMessage::V1(message) = transaction.message else {
                panic!("expected a v1 message");
            };
            message
        };

        let initial = build_message(TransactionConfig::for_simulation());
        let rebuilt = build_message(config);
        assert_eq!(rebuilt.config.compute_unit_limit, Some(110_000));
        assert_eq!(
            rebuilt.config.loaded_accounts_data_size_limit,
            Some(96 * 1024)
        );
        assert_eq!(rebuilt.config.heap_size, Some(64 * 1024));
        assert_eq!(rebuilt.config.priority_fee, Some(5_000));
        assert_eq!(rebuilt.instructions, initial.instructions);
        assert_eq!(rebuilt.account_keys, initial.account_keys);
        assert_eq!(rebuilt.header, initial.header);
        assert_eq!(rebuilt.lifetime_specifier, initial.lifetime_specifier);
    }

    #[test]
    fn rejects_invalid_resource_limits() {
        let draft = transfer_draft();
        let blockhash = Blockhash::new([9; 32]);
        for limit in [0, 1_400_001] {
            let config = TransactionConfig {
                compute_unit_limit: ComputeUnits::new(limit),
                ..TransactionConfig::for_simulation()
            };
            assert!(matches!(
                SolanaTransactionBuilder.build(&draft, blockhash, config),
                Err(TransactionBuilderError::InvalidComputeUnitLimit)
            ));
        }
        for limit in [0, 64 * 1024 * 1024 + 1] {
            let config = TransactionConfig {
                loaded_accounts_data_size_limit: TransactionByteSize::new(limit),
                ..TransactionConfig::for_simulation()
            };
            assert!(matches!(
                SolanaTransactionBuilder.build(&draft, blockhash, config),
                Err(TransactionBuilderError::InvalidLoadedAccountsDataSizeLimit)
            ));
        }
    }

    #[test]
    fn rejects_an_unaligned_heap_size() {
        let config = TransactionConfig {
            heap_size: Some(TransactionByteSize::new(32 * 1024 + 1)),
            ..TransactionConfig::for_simulation()
        };
        assert!(matches!(
            SolanaTransactionBuilder.build(&transfer_draft(), Blockhash::new([9; 32]), config),
            Err(TransactionBuilderError::BuildFailed(_))
        ));
    }

    #[test]
    fn rejects_an_empty_draft() {
        let draft = TransactionDraft {
            fee_payer: AccountAddress::new([1; 32]),
            instructions: vec![],
        };
        assert!(matches!(
            SolanaTransactionBuilder.build(
                &draft,
                Blockhash::new([9; 32]),
                TransactionConfig::for_simulation()
            ),
            Err(TransactionBuilderError::NoInstructions)
        ));
    }

    #[test]
    fn builds_a_v1_transaction_larger_than_the_v0_limit() {
        let payer = AccountAddress::new([1; 32]);
        let draft = TransactionDraft {
            fee_payer: payer,
            instructions: (2..=32)
                .map(|recipient| InstructionDraft::TransferSol {
                    source: payer,
                    destination: AccountAddress::new([recipient; 32]),
                    amount: Lamports::new(1),
                })
                .collect(),
        };
        let unsigned = SolanaTransactionBuilder
            .build(
                &draft,
                Blockhash::new([9; 32]),
                TransactionConfig::for_simulation(),
            )
            .unwrap();
        assert!(unsigned.transaction.value().len() > 1232);
        let transaction: VersionedTransaction =
            wincode::deserialize(unsigned.transaction.value()).unwrap();
        assert_eq!(transaction.message.instructions().len(), 31);
        assert_eq!(transaction.signatures.len(), 1);
    }

    #[test]
    fn checks_the_v1_size_limit_including_signature_slots() {
        let payer = Address::from([1; 32]);
        let mut message = v1::Message::try_compile_with_config(
            &payer,
            &[Instruction::new_with_bytes(
                Address::from([2; 32]),
                &[],
                vec![],
            )],
            Hash::new_from_array([9; 32]),
            SolanaTransactionBuilder::config(TransactionConfig::for_simulation()).unwrap(),
        )
        .unwrap();
        let overhead = SolanaTransactionBuilder::serialize(message.clone())
            .unwrap()
            .value()
            .len();
        message.instructions[0]
            .data
            .resize(v1::MAX_TRANSACTION_SIZE - overhead, 1);
        let unsigned = SolanaTransactionBuilder::serialize(message.clone()).unwrap();
        assert_eq!(unsigned.value().len(), 4096);
        assert!(unsigned.value().ends_with(&[0; v1::SIGNATURE_SIZE]));

        message.instructions[0].data.push(1);
        assert!(matches!(
            SolanaTransactionBuilder::serialize(message),
            Err(TransactionBuilderError::TransactionTooLarge {
                size: 4097,
                maximum: 4096
            })
        ));
    }

    #[test]
    fn rejects_more_instructions_than_v1_allows() {
        let instruction = InstructionDraft::TransferSol {
            source: AccountAddress::new([1; 32]),
            destination: AccountAddress::new([2; 32]),
            amount: Lamports::new(1),
        };
        let draft = TransactionDraft {
            fee_payer: AccountAddress::new([1; 32]),
            instructions: vec![instruction; usize::from(v1::MAX_INSTRUCTIONS) + 1],
        };
        assert!(matches!(
            SolanaTransactionBuilder.build(
                &draft,
                Blockhash::new([9; 32]),
                TransactionConfig::for_simulation()
            ),
            Err(TransactionBuilderError::BuildFailed(_))
        ));
    }

    #[test]
    fn returns_an_error_if_the_message_cannot_index_all_account_keys() {
        let payer = AccountAddress::new([1; 32]);
        let instructions = (0u16..256)
            .map(|index| {
                let mut bytes = [7; 32];
                bytes[..2].copy_from_slice(&index.to_le_bytes());
                InstructionDraft::TransferSol {
                    source: payer,
                    destination: AccountAddress::new(bytes),
                    amount: Lamports::new(1),
                }
            })
            .collect();
        let draft = TransactionDraft {
            fee_payer: payer,
            instructions,
        };
        assert!(matches!(
            SolanaTransactionBuilder.build(
                &draft,
                Blockhash::new([9; 32]),
                TransactionConfig::for_simulation()
            ),
            Err(TransactionBuilderError::BuildFailed(_))
        ));
    }
}
