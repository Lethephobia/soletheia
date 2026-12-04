import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../../account.dart';
import '../../l10n.dart';
import '../../token.dart';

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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TokenDetailSection(
      children: [
        _schedule(
          l10n,
          l10n.mintExtensionNewerTransferFee,
          config.newerTransferFee,
        ),
        _schedule(
          l10n,
          l10n.mintExtensionOlderTransferFee,
          config.olderTransferFee,
        ),
        TokenDetailField(
          label: l10n.mintExtensionWithheldAmount,
          value: Text(_amount(l10n, config.withheldAmount)),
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

  Widget _schedule(AppLocalizations l10n, String label, TransferFee fee) {
    final rate = fee.transferFeeBasisPoints;
    return TokenDetailField(
      label: label,
      value: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.mintExtensionTransferFee(
              rate.value,
              rate.toPercentageString(),
              fee.epoch.value.toString(),
            ),
          ),
          Text(l10n.mintExtensionMaximumFee(_amount(l10n, fee.maximumFee))),
        ],
      ),
    );
  }

  String _amount(AppLocalizations l10n, TokenAmount amount) {
    final value = amount.toDecimalString(decimals);
    final unit = symbol?.value;
    return unit == null || unit.isEmpty
        ? value
        : l10n.tokenAmountWithSymbol(value, unit);
  }

  Widget _authority(
    AppLocalizations l10n,
    String label,
    AccountAddress? authority,
  ) {
    return TokenDetailField(
      label: label,
      value: authority == null
          ? Text(l10n.mintExtensionUnsetAddress)
          : AccountListTile(address: authority),
    );
  }
}
