import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:application/transaction.dart';

import '../../rust_bridge/api/transaction/build_transaction.dart' as rust;
import '../../rust_bridge/application/account/account_address.dart' as rust;
import '../../rust_bridge/application/nft/nft_asset_id.dart' as rust;
import '../../rust_bridge/application/token/lamports.dart' as rust;
import '../../rust_bridge/application/token/mint_account_address.dart' as rust;
import '../../rust_bridge/application/token/token_account_address.dart' as rust;
import '../../rust_bridge/application/token/token_amount.dart' as rust;
import '../../rust_bridge/application/token/token_decimals.dart' as rust;
import '../../rust_bridge/application/token/token_program.dart' as rust;
import '../../rust_bridge/application/transaction/blockhash.dart' as rust;
import '../../rust_bridge/application/transaction/compute_units.dart' as rust;
import '../../rust_bridge/application/transaction/instruction_draft.dart'
    as rust;
import '../../rust_bridge/application/transaction/transaction_builder_error.dart'
    as rust;
import '../../rust_bridge/application/transaction/transaction_byte_size.dart'
    as rust;
import '../../rust_bridge/application/transaction/transaction_config.dart'
    as rust;
import '../../rust_bridge/application/transaction/transaction_draft.dart'
    as rust;
import '../../rust_bridge/application/transaction/transaction_memo.dart'
    as rust;
import '../../rust_bridge/lib.dart' as rust;

final class RustTransactionBuilder implements TransactionBuilder {
  const RustTransactionBuilder();

  @override
  Future<BuiltTransaction> build({
    required TransactionDraft draft,
    required Blockhash recentBlockhash,
    required TransactionConfig config,
  }) async {
    try {
      final built = await rust.buildTransaction(
        draft: rust.TransactionDraft(
          feePayer: rust.AccountAddress(
            value: rust.U8Array32(draft.feePayer.bytes),
          ),
          instructions: draft.instructions.map(_instruction).toList(),
        ),
        recentBlockhash: rust.Blockhash(
          value: rust.U8Array32(recentBlockhash.bytes),
        ),
        config: _config(config),
      );
      return BuiltTransaction(
        transaction: SignableTransaction(built.transaction.value),
        accounts: [
          for (final account in built.accounts)
            TransactionAccount(
              pubkey: AccountAddress(account.pubkey.value.inner),
              signer: account.signer,
              writable: account.writable,
              source: TransactionAccountSource.transaction,
            ),
        ],
      );
    } on rust.TransactionBuilderError catch (error) {
      throw switch (error) {
        rust.TransactionBuilderError_NoInstructions() =>
          const NoTransactionInstructions(),
        rust.TransactionBuilderError_InvalidComputeUnitLimit() =>
          const InvalidComputeUnitLimit(),
        rust.TransactionBuilderError_InvalidLoadedAccountsDataSizeLimit() =>
          const InvalidLoadedAccountsDataSizeLimit(),
        rust.TransactionBuilderError_TransactionTooLarge(
          :final size,
          :final maximum,
        ) =>
          TransactionTooLarge(size: size.toInt(), maximum: maximum.toInt()),
        rust.TransactionBuilderError_BuildFailed() => TransactionBuildFailed(
          error,
        ),
      };
    }
  }

  static rust.TransactionConfig _config(TransactionConfig config) {
    final computeUnits = config.computeUnitLimit?.value;
    final dataSize = config.loadedAccountsDataSizeLimit;
    final heapSize = config.heapSize;
    final priorityFee = config.priorityFee?.value;
    if (computeUnits == null || computeUnits.bitLength > 32) {
      throw const InvalidComputeUnitLimit();
    }
    if (dataSize == null) throw const InvalidLoadedAccountsDataSizeLimit();

    if (priorityFee != null && priorityFee.bitLength > 64) {
      throw const TransactionLamportsOutOfRange();
    }

    return rust.TransactionConfig(
      computeUnitLimit: rust.ComputeUnits(value: computeUnits.toInt()),
      loadedAccountsDataSizeLimit: rust.TransactionByteSize(
        value: dataSize.value,
      ),
      heapSize: heapSize == null
          ? null
          : rust.TransactionByteSize(value: heapSize.value),
      priorityFee: priorityFee == null
          ? null
          : rust.Lamports(value: priorityFee),
    );
  }

  static rust.InstructionDraft _instruction(InstructionDraft instruction) {
    switch (instruction) {
      case TransferSolInstructionDraft(
        :final source,
        :final destination,
        :final amount,
      ):
        final lamports = switch (amount) {
          FixedTransferSolAmount(:final lamports) => lamports,
          MaxTransferSolAmount() => throw const UnresolvedTransferSolAmount(),
        };
        if (lamports.value.bitLength > 64) {
          throw const TransactionLamportsOutOfRange();
        }
        return rust.InstructionDraft.transferSol(
          source: rust.AccountAddress(value: rust.U8Array32(source.bytes)),
          destination: rust.AccountAddress(
            value: rust.U8Array32(destination.bytes),
          ),
          amount: rust.Lamports(value: lamports.value),
        );

      case MplCoreTransferV1InstructionDraft(
        :final asset,
        :final collection,
        :final payer,
        :final authority,
        :final newOwner,
      ):
        return rust.InstructionDraft.mplCoreTransferV1(
          asset: rust.NftAssetId(
            value: rust.AccountAddress(
              value: rust.U8Array32(asset.value.bytes),
            ),
          ),
          collection: collection == null
              ? null
              : rust.AccountAddress(value: rust.U8Array32(collection.bytes)),
          payer: rust.AccountAddress(value: rust.U8Array32(payer.bytes)),
          authority: rust.AccountAddress(
            value: rust.U8Array32(authority.bytes),
          ),
          newOwner: rust.AccountAddress(value: rust.U8Array32(newOwner.bytes)),
        );

      case TransferCheckedInstructionDraft(
        :final tokenProgram,
        :final source,
        :final mint,
        :final destination,
        :final authority,
        :final amount,
        :final decimals,
      ):
        if (amount.value.bitLength > 64) {
          throw const TransactionTokenAmountOutOfRange();
        }
        return rust.InstructionDraft.transferChecked(
          tokenProgram: switch (tokenProgram) {
            TokenProgram.original => rust.TokenProgram.original,
            TokenProgram.token2022 => rust.TokenProgram.token2022,
          },
          source: rust.TokenAccountAddress(
            value: rust.AccountAddress(
              value: rust.U8Array32(source.value.bytes),
            ),
          ),
          mint: rust.MintAccountAddress(
            value: rust.AccountAddress(value: rust.U8Array32(mint.value.bytes)),
          ),
          destination: rust.TokenAccountAddress(
            value: rust.AccountAddress(
              value: rust.U8Array32(destination.value.bytes),
            ),
          ),
          authority: rust.AccountAddress(
            value: rust.U8Array32(authority.bytes),
          ),
          amount: rust.TokenAmount(value: amount.value),
          decimals: rust.TokenDecimals(value: decimals.value),
        );

      case BurnCheckedInstructionDraft(
        :final tokenProgram,
        :final account,
        :final mint,
        :final authority,
        :final amount,
        :final decimals,
      ):
        if (amount.value.bitLength > 64) {
          throw const TransactionTokenAmountOutOfRange();
        }
        return rust.InstructionDraft.burnChecked(
          tokenProgram: switch (tokenProgram) {
            TokenProgram.original => rust.TokenProgram.original,
            TokenProgram.token2022 => rust.TokenProgram.token2022,
          },
          account: rust.TokenAccountAddress(
            value: rust.AccountAddress(
              value: rust.U8Array32(account.value.bytes),
            ),
          ),
          mint: rust.MintAccountAddress(
            value: rust.AccountAddress(value: rust.U8Array32(mint.value.bytes)),
          ),
          authority: rust.AccountAddress(
            value: rust.U8Array32(authority.bytes),
          ),
          amount: rust.TokenAmount(value: amount.value),
          decimals: rust.TokenDecimals(value: decimals.value),
        );

      case CloseAccountInstructionDraft(
        :final tokenProgram,
        :final account,
        :final destination,
        :final owner,
      ):
        return rust.InstructionDraft.closeAccount(
          tokenProgram: switch (tokenProgram) {
            TokenProgram.original => rust.TokenProgram.original,
            TokenProgram.token2022 => rust.TokenProgram.token2022,
          },
          account: rust.TokenAccountAddress(
            value: rust.AccountAddress(
              value: rust.U8Array32(account.value.bytes),
            ),
          ),
          destination: rust.AccountAddress(
            value: rust.U8Array32(destination.bytes),
          ),
          owner: rust.AccountAddress(value: rust.U8Array32(owner.bytes)),
        );

      case MemoInstructionDraft(:final memo):
        return rust.InstructionDraft.memo(
          memo: rust.TransactionMemo(value: memo.value),
        );

      case CreateIdempotentInstructionDraft(
        :final funder,
        :final wallet,
        :final tokenProgram,
        :final mint,
      ):
        return rust.InstructionDraft.createIdempotent(
          funder: rust.AccountAddress(value: rust.U8Array32(funder.bytes)),
          wallet: rust.AccountAddress(value: rust.U8Array32(wallet.bytes)),
          tokenProgram: switch (tokenProgram) {
            TokenProgram.original => rust.TokenProgram.original,
            TokenProgram.token2022 => rust.TokenProgram.token2022,
          },
          mint: rust.MintAccountAddress(
            value: rust.AccountAddress(value: rust.U8Array32(mint.value.bytes)),
          ),
        );
    }
  }
}
