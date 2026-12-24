import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../account/account.dart';
import '../../token/mint_account.dart';
import '../../token/mint_display_info.dart';
import '../../transaction/instruction_mint.dart';
import '../../transaction/instruction_mints.dart';
import 'burn_checked_account.dart';

part 'burn_checked_accounts.g.dart';

@riverpod
FutureOr<List<BurnCheckedAccount>> burnCheckedAccounts(
  Ref ref,
  TransactionDraft preceding, {
  MintAccountAddress? initialMint,
  TokenAccountAddress? initialAccount,
  BurnCheckedInstructionDraft? original,
}) {
  final sources = <InstructionMint>[];
  if (initialAccount == null) {
    sources.addAll(
      ref.watch(instructionMintsProvider(includeFrozen: false)).requireValue,
    );
  }

  // A fixed token account or a burn added by Close may not appear in holdings.
  final address = initialAccount ?? original?.account;
  if (address != null &&
      !sources.any(
        (item) => item.accounts.any((token) => token.address == address),
      )) {
    final result = ref
        .watch(accountProvider(address.value.toBase58()))
        .requireValue;
    if (result
        case DataAccountVariant(value: TokenAccountVariant(value: final token))
        when token.address == address && token.owner == preceding.feePayer) {
      final mint = ref
          .watch(mintAccountProvider(token.mint))
          .requireValue
          ?.mint;
      if (mint != null) {
        sources.add((
          mint: mint,
          accounts: [token],
          info: ref.watch(mintDisplayInfoProvider(token.mint, fallback: mint)),
        ));
      }
    }
  }

  final choices = <BurnCheckedAccount>[];
  for (final source in sources) {
    final mint = source.mint;
    if (initialMint != null && mint.address != initialMint) continue;
    for (final token in source.accounts) {
      if (token.owner != preceding.feePayer || !token.canBurn(mint)) continue;
      if (mint.isNonFungible && original?.account != token.address) continue;
      if (original != null &&
          token.address == original.account &&
          (mint.address != original.mint ||
              mint.program != original.tokenProgram ||
              mint.decimals != original.decimals ||
              token.owner != original.authority)) {
        continue;
      }
      final available = preceding.remainingTokenAmount(token);
      if (available == null || available.value == BigInt.zero) continue;
      choices.add((
        account: token,
        mint: mint,
        info: source.info,
        available: available,
      ));
    }
  }
  return choices;
}
