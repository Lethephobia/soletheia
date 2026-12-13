import 'package:application/token.dart';
import 'package:application/transaction.dart';

import '../../rust_bridge/api/transaction/build_transaction.dart' as rust;
import '../../rust_bridge/application/account/account_address.dart' as rust;
import '../../rust_bridge/application/token/lamports.dart' as rust;
import '../../rust_bridge/application/token/mint_account_address.dart' as rust;
import '../../rust_bridge/application/token/token_account_address.dart' as rust;
import '../../rust_bridge/application/token/token_amount.dart' as rust;
import '../../rust_bridge/application/token/token_decimals.dart' as rust;
import '../../rust_bridge/application/token/token_program.dart' as rust;
import '../../rust_bridge/application/transaction/compute_units.dart' as rust;
import '../../rust_bridge/application/transaction/instruction_draft.dart'
    as rust;
import '../../rust_bridge/application/transaction/recent_blockhash.dart'
    as rust;
import '../../rust_bridge/application/transaction/transaction_builder_error.dart'
    as rust;
import '../../rust_bridge/application/transaction/transaction_byte_size.dart'
    as rust;
import '../../rust_bridge/application/transaction/transaction_config.dart'
    as rust;
import '../../rust_bridge/application/transaction/transaction_draft.dart'
    as rust;
import '../../rust_bridge/lib.dart' as rust;

final class RustTransactionBuilder implements TransactionBuilder {
  const RustTransactionBuilder();

  @override
  Future<UnsignedTransaction> build({
    required TransactionDraft draft,
    required RecentBlockhash recentBlockhash,
    required TransactionConfig config,
  }) async {
    try {
      final transaction = await rust.buildTransaction(
        draft: rust.TransactionDraft(
          feePayer: rust.AccountAddress(
            value: rust.U8Array32(draft.feePayer.bytes),
          ),
          instructions: draft.instructions.map(_instruction).toList(),
        ),
        recentBlockhash: rust.RecentBlockhash(
          value: rust.U8Array32(recentBlockhash.bytes),
        ),
        config: _config(config),
      );
      return UnsignedTransaction(transaction.value);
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
      case SystemTransferInstructionDraft(
        :final from,
        :final to,
        :final lamports,
      ):
        if (lamports.value.bitLength > 64) {
          throw const TransactionLamportsOutOfRange();
        }
        return rust.InstructionDraft.systemTransfer(
          from: rust.AccountAddress(value: rust.U8Array32(from.bytes)),
          to: rust.AccountAddress(value: rust.U8Array32(to.bytes)),
          lamports: rust.Lamports(value: lamports.value),
        );

      case TokenTransferCheckedInstructionDraft(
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
        return rust.InstructionDraft.tokenTransferChecked(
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

      case CreateAssociatedTokenAccountInstructionDraft(
        :final payer,
        :final owner,
        :final tokenProgram,
        :final mint,
      ):
        return rust.InstructionDraft.createAssociatedTokenAccount(
          payer: rust.AccountAddress(value: rust.U8Array32(payer.bytes)),
          owner: rust.AccountAddress(value: rust.U8Array32(owner.bytes)),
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
