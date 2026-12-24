import 'package:application/account.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../account.dart';
import '../../account/account_type_label.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../shell/account_tokens.dart';
import '../../token/token_detail_scaffold.dart';
import '../metadata_account_detail.dart';
import '../mint_detail.dart';
import '../mpl_core_asset_detail.dart';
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
  static const _progressHeight = 4.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = accountDetailViewModelProvider(address);
    final state = ref.watch(provider);
    final progress = SizedBox(
      height: _progressHeight,
      child: state.isRetrying
          ? LinearProgressIndicator(
              semanticsLabel: l10n.accountDetailRefreshing,
            )
          : null,
    );
    final String title;
    final Widget body;
    switch (state.account) {
      case AsyncData(value: final account?):
        switch (account) {
          case ProgramAccountVariant(:final value):
            return ProgramDetailView(
              account: value,
              leading: leading,
              progress: progress,
            );
          case DataAccountVariant(value: MintAccountVariant(:final value)):
            return MintDetailView(
              mint: state.mint ?? value,
              info: state.displayInfo,
              leading: leading,
              progress: progress,
            );
          case DataAccountVariant(value: TokenAccountVariant(:final value)):
            return TokenAccountDetailView(
              account: value,
              isOwned:
                  state.isOwnedTokenAccount &&
                  AccountTokensShell.addressOf(context) == null,
              isCloseAuthority:
                  state.isTokenCloseAuthority &&
                  AccountTokensShell.addressOf(context) == null,
              mint: state.mint,
              symbol: state.displayInfo.symbol,
              nftName: state.mint?.isNonFungible == true
                  ? state.displayInfo.name?.value
                  : null,
              leading: leading,
              progress: progress,
            );
          case DataAccountVariant(
            value: TokenMetadataAccountVariant(:final value),
          ):
            return MetadataAccountDetailView(
              account: value,
              leading: leading,
              progress: progress,
            );
          case DataAccountVariant(
            value: MplCoreAssetAccountVariant(:final value),
          ):
            return MplCoreAssetDetailView(
              asset: value,
              info: state.displayInfo,
              leading: leading,
              progress: progress,
            );
          case SystemAccountVariant() ||
              DataAccountVariant(
                value: TokenMultisigAccountVariant() ||
                    OtherDataAccountVariant(),
              ):
            title = accountTypeLabel(l10n, account).$1;
            body = AccountDetailBody(account: account);
        }
      case AsyncError() || AsyncLoading():
        title = l10n.accountKindUnknown;
        body = SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: CircularProgressIndicator(
              semanticsLabel: l10n.accountDetailLoading,
            ),
          ),
        );
      case AsyncData():
        title = l10n.accountKindUnknown;
        body = DetailPaneContent.sliver(
          padding: _padding,
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AccountActions(showTokens: true),
                const SizedBox(height: 16),
                CopyableAddress(
                  address: address,
                  copyTooltip: l10n.accountCopyAddress,
                  copiedMessage: l10n.accountAddressCopied,
                ),
                Text(l10n.accountNotFound),
              ],
            ),
          ),
        );
    }
    return TokenDetailScaffold(
      address: address,
      title: title,
      progress: progress,
      leading: leading,
      body: body,
    );
  }
}
