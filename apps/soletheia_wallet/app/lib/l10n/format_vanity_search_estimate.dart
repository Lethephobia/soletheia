import 'package:application/vanity.dart';
import 'package:intl/intl.dart';

import 'app_localizations.dart';

({String? attempts, String? time}) formatVanitySearchEstimate(
  AppLocalizations l10n,
  VanitySearchEstimate? estimate,
) {
  const scientificNotationThreshold = 1e15;
  if (estimate == null || !estimate.expectedAttempts.isFinite) {
    return (attempts: null, time: null);
  }

  String formatDuration(double seconds) {
    final (unit, value) = switch (seconds) {
      < 60 => ('seconds', seconds),
      < 3600 => ('minutes', seconds / 60),
      < 86400 => ('hours', seconds / 3600),
      < 31557600 => ('days', seconds / 86400),
      _ => ('years', seconds / 31557600),
    };
    final formatted = value >= scientificNotationThreshold || value < 0.01
        ? value.toStringAsExponential(1)
        : NumberFormat.decimalPatternDigits(
            locale: l10n.localeName,
            decimalDigits: value < 1
                ? 2
                : value < 10
                ? 1
                : 0,
          ).format(value);
    return l10n.vanitySearchDuration(unit, formatted);
  }

  final attempts = estimate.expectedAttempts;
  final median = estimate.medianSeconds;
  final percentile95 = estimate.percentile95Seconds;
  return (
    attempts: l10n.vanitySearchExpectedAttempts(
      attempts >= scientificNotationThreshold
          ? attempts.toStringAsExponential(2)
          : NumberFormat.decimalPattern(l10n.localeName)
                .format(attempts.ceil()),
    ),
    time:
        median != null &&
            median.isFinite &&
            percentile95 != null &&
            percentile95.isFinite
        ? l10n.vanitySearchEstimatedTime(
            formatDuration(median),
            formatDuration(percentile95),
          )
        : null,
  );
}
