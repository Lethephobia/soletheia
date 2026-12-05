import 'package:application/account.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../account.dart';
import '../../account/account_type_label.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../token/token_detail_scaffold.dart';
import '../metadata_account_detail.dart';
import '../mint_detail.dart';
import '../program_detail.dart';
import '../token_account_detail.dart';
import 'account_detail_body.dart';
import 'account_detail_view_model.dart';

class AccountDetailView extends ConsumerWidget {
  const AccountDetailView({
    super.key,
    required this.address,
    this.leading,
  });

  final String address;
  final Widget? leading;
  static const _padding = EdgeInsets.all(16);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = accountDetailViewModelProvider(address);
    final state = ref.watch(provider);
    final String title;
    final Widget body;
    switch (state.account) {
      case AsyncData(value: final account?):
        switch (account) {
          case ProgramAccountVariant(:final value):
            return ProgramDetailView(account: value, leading: leading);
          case DataAccountVariant(value: MintAccountVariant(:final value)):
            return MintDetailView(
              mint: state.mint ?? value,
              info: state.displayInfo,
              leading: leading,
            );
          case DataAccountVariant(value: TokenAccountVariant(:final value)):
            return TokenAccountDetailView(
              account: value,
              decimals: state.mint?.decimals,
              symbol: state.displayInfo.symbol,
              leading: leading,
            );
          case DataAccountVariant(
            value: TokenMetadataAccountVariant(:final value),
          ):
            return MetadataAccountDetailView(account: value, leading: leading);
          case SystemAccountVariant() ||
              DataAccountVariant(
                value: TokenMultisigAccountVariant() ||
                    OtherDataAccountVariant(),
              ):
            title = accountTypeLabel(l10n, account).$1;
            body = AccountDetailBody(account: account);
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
    return TokenDetailScaffold(
      address: address,
      title: title,
      leading: leading,
      body: body,
    );
  }
}
