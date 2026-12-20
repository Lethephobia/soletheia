import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../clipboard/copy_value_button.dart';
import '../../l10n.dart';
import '../../token/token_account_avatar.dart';
import '../../transaction/create_idempotent_associated_token_account_view_model.dart';
import '../../transaction/transaction_wallet_address.dart';

class CreateIdempotentAssociatedTokenAccount extends ConsumerWidget {
  const CreateIdempotentAssociatedTokenAccount({
    super.key,
    required this.wallet,
    required this.mint,
    required this.tokenProgram,
    required this.info,
  });

  final AccountAddress wallet;
  final MintAccountAddress mint;
  final TokenProgram tokenProgram;
  final TokenDisplayInfo info;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final address = ref.watch(
      createIdempotentAssociatedTokenAccountViewModelProvider(
        wallet: wallet,
        mint: mint,
        tokenProgram: tokenProgram,
      ),
    );
    return switch (address) {
      AsyncData(:final value) => TransactionWalletAddress(
        label: l10n.createIdempotentInstructionAssociatedTokenAccount,
        address: value.value,
        avatar: TokenAccountAvatar(owner: wallet, info: info),
        trailing: CopyValueButton(
          value: value.value.toBase58(),
          copyTooltip: l10n.createIdempotentInstructionCopyAddress,
          copiedMessage: l10n.accountAddressCopied,
          copyFailureMessage: l10n.addressCopyError,
        ),
      ),
      AsyncLoading() => Center(
        child: CircularProgressIndicator(
          semanticsLabel:
              l10n.createIdempotentInstructionAssociatedTokenAccount,
        ),
      ),
      AsyncError() => Text(
        l10n.createIdempotentInstructionDerivationError,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
    };
  }
}
