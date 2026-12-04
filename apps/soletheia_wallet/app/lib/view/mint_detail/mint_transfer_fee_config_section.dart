import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../account.dart';
import '../../l10n.dart';
import '../../token.dart';
import 'format_mint_amount.dart';
import 'mint_detail_group.dart';
import 'mint_detail_view_model.dart';

class MintTransferFeeConfigSection extends ConsumerWidget {
  const MintTransferFeeConfigSection({
    super.key,
    required this.mint,
    required this.config,
    required this.symbol,
  });

  final MintAccount mint;
  final MintExtensionTransferFeeConfig config;
  final TokenSymbol? symbol;

  static const _groupSpacing = 16.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final currentEpoch = ref.watch(
      mintDetailViewModelProvider(mint).select((state) => state.currentEpoch),
    );
    final (heading, schedules) = switch (currentEpoch) {
      null => (
        l10n.mintExtensionTransferFeeConfigHeading,
        [
          _schedule(
            context,
            config.newerTransferFee,
            l10n.mintExtensionNewerTransferFee,
          ),
          _schedule(
            context,
            config.olderTransferFee,
            l10n.mintExtensionOlderTransferFee,
          ),
        ],
      ),
      final epoch when epoch.value < config.newerTransferFee.epoch.value => (
        l10n.mintExtensionTransferFeeConfigHeadingWithEpoch(
          epoch.value.toString(),
        ),
        [
          _schedule(
            context,
            config.olderTransferFee,
            l10n.mintExtensionCurrentTransferFee,
          ),
          _schedule(
            context,
            config.newerTransferFee,
            l10n.mintExtensionScheduledTransferFee,
          ),
        ],
      ),
      _ => (
        l10n.mintExtensionTransferFeeConfigHeading,
        [
          _schedule(
            context,
            config.newerTransferFee,
            l10n.mintExtensionTransferFeeDetails,
          ),
        ],
      ),
    };
    return TokenDetailSection(
      spacing: _groupSpacing,
      children: [
        MintDetailGroup(
          heading: heading,
          child: TokenDetailSection(children: schedules),
        ),
        MintDetailGroup(
          heading: l10n.mintExtensionWithheldAmount,
          child: TokenAmountLabel(
            amount: formatMintAmount(
              config.withheldAmount,
              mint.decimals,
              l10n.localeName,
            ),
            symbol: symbol,
            symbolStyle: TextStyle(color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
        _authority(
          l10n,
          l10n.mintExtensionTransferFeeConfigAuthority,
          config.transferFeeConfigAuthority,
        ),
        _authority(
          l10n,
          l10n.mintExtensionWithdrawWithheldAuthority,
          config.withdrawWithheldAuthority,
        ),
      ],
    );
  }

  Widget _schedule(
    BuildContext context,
    TransferFee fee,
    String Function(String epoch, String maximumFee) supportingText,
  ) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final rate = fee.transferFeeBasisPoints;
    final amount = formatMintAmount(
      fee.maximumFee,
      mint.decimals,
      l10n.localeName,
    );
    final unit = symbol?.value.trim() ?? '';
    final maximumFee = unit.isEmpty
        ? amount
        : l10n.tokenAmountWithSymbol(amount, unit);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.mintExtensionTransferFeeRate(
            rate.toPercentageString(),
            rate.value,
          ),
        ),
        Text(
          supportingText(fee.epoch.value.toString(), maximumFee),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _authority(
    AppLocalizations l10n,
    String label,
    AccountAddress? authority,
  ) {
    return MintDetailGroup(
      heading: label,
      child: authority == null
          ? Text(l10n.mintExtensionUnsetAddress)
          : AccountListTile(address: authority),
    );
  }
}
