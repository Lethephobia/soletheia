import 'package:application/account.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../account.dart';
import '../../account/account_type_label.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../wallet_account/wallet_account_menu_button.dart';
import '../metadata_account_detail/metadata_account_detail.dart';
import '../mint_detail/mint_detail.dart';
import '../program_detail.dart';
import '../token_account_detail/token_account_detail.dart';
import 'account_data_detail.dart';
import 'account_detail_view_model.dart';

class AccountDetailView extends ConsumerWidget {
  const AccountDetailView({super.key, required this.address, this.leading});

  final String address;
  final Widget? leading;
  static const _padding = EdgeInsets.all(16);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = accountDetailViewModelProvider(address);
    final state = ref.watch(provider);
    final wide = PaneBreakpoint.of(context).isAtLeast(Bp.expanded);
    final surface = Theme.of(context).colorScheme.surface;
    final String title;
    final Widget body;
    switch (state.account) {
      case AsyncData(value: final account?):
        title = accountTypeLabel(l10n, account).$1;
        switch (account) {
          case ProgramAccountVariant():
            return ProgramDetailView(programId: address, leading: leading);
          case MintAccountVariant(:final value):
            body = MintDetail(state.mint ?? value, symbol: state.symbol);
          case TokenAccountVariant(:final value):
            body = TokenAccountDetail(
              account: value,
              decimals: state.mint?.decimals,
              symbol: state.symbol,
            );
          case TokenMetadataAccountVariant(:final value):
            body = MetadataAccountDetail(
              metadata: value.metadata,
              mint: value.mint,
            );
          case SystemAccountVariant() ||
              TokenMultisigAccountVariant() ||
              OtherDataAccountVariant():
            body = AccountDataDetail(account: account);
        }
      case AsyncLoading():
        title = l10n.accountKindUnknown;
        body = const SliverToBoxAdapter(child: LinearProgressIndicator());
      case AsyncData() || AsyncError():
        title = l10n.accountKindUnknown;
        body = SliverPadding(
          padding: DetailPane.contentPaddingOf(context, _padding),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CopyableAddress(
                  address: address,
                  copyTooltip: l10n.accountCopyAddress,
                  copiedMessage: l10n.accountAddressCopied,
                ),
                Text(
                  state.account.hasError
                      ? l10n.accountReadFailure
                      : l10n.accountNotFound,
                ),
                if (state.account.hasError)
                  TextButton(
                    onPressed: ref.read(provider.notifier).retry,
                    child: Text(l10n.accountReadRetry),
                  ),
              ],
            ),
          ),
        );
    }
    final scaffold = Scaffold(
      backgroundColor: surface,
      appBar: AppBar(
        leading: leading,
        title: Text(title),
        backgroundColor: surface,
        scrolledUnderElevation: 0,
        actions: wide ? null : const [WalletAccountMenuButton()],
      ),
      body: SafeArea(
        child: DetailSelectionArea(
          child: CustomScrollView(
            primary: false,
            key: PageStorageKey(address),
            slivers: [body],
          ),
        ),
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
