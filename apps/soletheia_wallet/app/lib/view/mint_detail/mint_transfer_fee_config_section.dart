import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../../account.dart';
import '../../l10n.dart';
import '../../token.dart';
import 'format_mint_amount.dart';
import 'mint_detail_group.dart';

class MintTransferFeeConfigSection extends StatelessWidget {
  const MintTransferFeeConfigSection({
    super.key,
    required this.config,
    required this.decimals,
    required this.symbol,
  });

  final MintExtensionTransferFeeConfig config;
  final TokenDecimals decimals;
  final TokenSymbol? symbol;

  static const _groupSpacing = 16.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return TokenDetailSection(
      spacing: _groupSpacing,
      children: [
        MintDetailGroup(
          heading: l10n.mintExtensionTransferFeeConfigHeading,
          child: TokenDetailSection(
            children: [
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
        ),
        MintDetailGroup(
          heading: l10n.mintExtensionWithheldAmount,
          child: TokenAmountLabel(
            amount: formatMintAmount(
              config.withheldAmount,
              decimals,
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
    final amount = formatMintAmount(fee.maximumFee, decimals, l10n.localeName);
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
