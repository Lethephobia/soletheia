import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import '../../token.dart';
import 'mint_detail_group.dart';

class MintInterestBearingSection extends StatelessWidget {
  const MintInterestBearingSection({super.key, required this.config});

  final MintExtensionInterestBearingConfig config;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return MintDetailGroup(
      heading: l10n.mintExtensionInterestBearingConfigHeading,
      child: TokenDetailSection(
        children: [
          TokenDetailField(
            label: l10n.mintExtensionCurrentRate,
            value: DetailValueText.numbers(_rate(l10n, config.currentRate)),
          ),
          TokenDetailField(
            label: l10n.mintExtensionPreUpdateAverageRate,
            value: DetailValueText.numbers(
              _rate(l10n, config.preUpdateAverageRate),
            ),
          ),
          TokenDetailField(
            label: l10n.mintExtensionInitializationTimestamp,
            value: _timestamp(l10n, config.initializationTimestamp),
          ),
          TokenDetailField(
            label: l10n.mintExtensionLastUpdateTimestamp,
            value: _timestamp(l10n, config.lastUpdateTimestamp),
          ),
          TokenAuthorityField(
            label: l10n.mintExtensionRateAuthority,
            authority: config.rateAuthority,
          ),
        ],
      ),
    );
  }

  String _rate(AppLocalizations l10n, InterestRateBasisPoints rate) {
    return l10n.mintExtensionInterestRate(
      rate.value,
      rate.toPercentageString(),
    );
  }

  Widget _timestamp(AppLocalizations l10n, UnixTimestamp timestamp) {
    final dateTime = timestamp.toUtcDateTime()?.toIso8601String();
    final seconds = formatDecimal(timestamp.value.toString(), l10n.localeName);
    return dateTime == null
        ? DetailValueText.numbers(l10n.mintExtensionUnixTime(seconds))
        : DetailValueText.parts(
            l10n.mintExtensionDateTime(dateTime, seconds),
            values: [dateTime, seconds],
          );
  }
}
