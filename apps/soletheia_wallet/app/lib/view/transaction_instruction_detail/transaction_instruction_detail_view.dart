import 'package:application/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import '../../transaction/transaction_logs_button.dart';
import '../../wallet_account/wallet_account_menu_button.dart';
import 'transaction_instruction_detail_view_model.dart';
import 'transaction_instruction_fields.dart';

class TransactionInstructionDetailView extends ConsumerWidget {
  const TransactionInstructionDetailView({
    super.key,
    required this.signature,
    required this.position,
    this.leading,
  });

  final String signature;
  final String position;
  final Widget? leading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(
      transactionInstructionDetailViewModelProvider(
        signature,
        position.split(',').last,
      ),
    );
    final l10n = AppLocalizations.of(context);
    final wide = PaneBreakpoint.of(context).isAtLeast(Bp.expanded);
    final surface = Theme.of(context).colorScheme.surface;
    final title = switch (result.value?.item) {
      null => l10n.transactionInstructionDetailTitle,
      final item =>
        item.instructionName ??
            switch (item.innerIndex) {
              null => l10n.transactionDetailInstruction(item.index),
              final inner => l10n.transactionDetailInnerInstruction(
                item.index,
                inner,
              ),
            },
    };
    final scaffold = Scaffold(
      backgroundColor: surface,
      appBar: AppBar(
        backgroundColor: surface,
        scrolledUnderElevation: 0,
        leading: leading,
        title: Text(title),
        actions: [
          TransactionLogsButton(
            signature: signature,
            position: position.split(',').last,
          ),
          if (!wide) const WalletAccountMenuButton(),
        ],
      ),
      body: SafeArea(
        child: switch (result) {
          AsyncData(value: final state?) => TransactionInstructionFields(
            signature: signature,
            position: position,
            item: state.item,
            accounts: state.accounts,
            invocations: state.invocations,
            decoded: state.decoded,
          ),
          AsyncLoading() || AsyncError(retrying: true) => Center(
            child: CircularProgressIndicator(
              semanticsLabel: l10n.transactionDetailLoading,
            ),
          ),
          AsyncError(error: UnsupportedTransactionVersion()) => Center(
            child: Text(l10n.transactionDetailUnsupportedVersion),
          ),
          AsyncError() || AsyncData() => Center(
            child: Text(l10n.transactionInstructionDetailUnavailable),
          ),
        },
      ),
    );
    if (!wide) return scaffold;
    return Card.filled(
      color: surface,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: scaffold,
    );
  }
}
