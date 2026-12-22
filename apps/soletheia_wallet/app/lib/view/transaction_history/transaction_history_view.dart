import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import '../../wallet_account/wallet_account_menu_button.dart';
import 'transaction_history_filter_chip.dart';
import 'transaction_history_filter_view_model.dart';
import 'transaction_history_list.dart';
import 'transaction_history_view_model.dart';

class TransactionHistoryView extends ConsumerWidget {
  const TransactionHistoryView({super.key, this.selectedSignature});

  final String? selectedSignature;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final latest = ref.watch(
      transactionHistoryViewModelProvider.select((state) => state.latest),
    );
    final l10n = AppLocalizations.of(context);
    final address = ref.watch(
      transactionHistoryFilterViewModelProvider.select(
        (filter) => filter?.address,
      ),
    );
    final list = switch (latest) {
      AsyncData() || AsyncError(hasValue: true) => TransactionHistoryList(
        key: PageStorageKey(address),
        selectedSignature: selectedSignature,
      ),
      AsyncLoading() || AsyncError() => Center(
        child: CircularProgressIndicator(
          semanticsLabel: l10n.transactionHistoryLoading,
        ),
      ),
    };
    final wide = PaneBreakpoint.of(context).isAtLeast(Bp.expanded);
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (address != null)
          Padding(
            padding: EdgeInsets.fromLTRB(16, wide ? 0 : 8, 16, 8),
            child: TransactionHistoryFilterChip(
              hasDetail: selectedSignature != null,
            ),
          ),
        Expanded(child: list),
      ],
    );
    if (wide) return body;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: const [WalletAccountMenuButton()],
        title: Text(l10n.transactionHistoryTitle),
      ),
      body: SafeArea(child: body),
    );
  }
}
