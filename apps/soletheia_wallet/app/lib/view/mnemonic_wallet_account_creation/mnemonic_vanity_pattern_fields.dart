import 'package:application/application.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import 'mnemonic_wallet_account_creation_view_model.dart';

class MnemonicVanityPatternFields extends ConsumerWidget {
  const MnemonicVanityPatternFields({super.key});

  static const _fieldSpacing = 12.0;
  static const _helperSpacing = 4.0;
  static const _scientificNotationThreshold = 1e15;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(mnemonicWalletAccountCreationViewModelProvider);
    final model = ref.read(
      mnemonicWalletAccountCreationViewModelProvider.notifier,
    );
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final estimate = form.vanityEstimate;
    final attempts = estimate?.expectedAttempts;
    final error = switch (form.patternError) {
      EmptyVanityAddressPattern() =>
        l10n.mnemonicWalletAccountCreationVanityMissing,
      InvalidVanityAddressCharacters() =>
        l10n.mnemonicWalletAccountCreationVanityCharacters,
      VanityAddressPartTooLong() =>
        l10n.mnemonicWalletAccountCreationVanityTooLong(
          VanityAddressPattern.maxLength,
        ),
      null =>
        attempts != null && attempts.isInfinite
            ? l10n.mnemonicWalletAccountCreationVanityImpossible
            : null,
    };
    final helper = attempts == null || !attempts.isFinite
        ? l10n.mnemonicWalletAccountCreationVanityHint
        : l10n.mnemonicWalletAccountCreationVanityAttempts(
            attempts >= _scientificNotationThreshold
                ? attempts.toStringAsExponential(2)
                : NumberFormat.compact(locale: l10n.localeName)
                      .format(attempts.ceil()),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: _helperSpacing,
      children: [
        Row(
          spacing: _fieldSpacing,
          children: [
            for (final isPrefix in [true, false])
              Expanded(
                child: TextFormField(
                  initialValue: isPrefix ? form.prefix : form.suffix,
                  enabled: !form.isFormLocked,
                  keyboardType: TextInputType.visiblePassword,
                  autocorrect: false,
                  enableSuggestions: false,
                  spellCheckConfiguration:
                      const SpellCheckConfiguration.disabled(),
                  onChanged: isPrefix ? model.setPrefix : model.setSuffix,
                  decoration: InputDecoration(
                    labelText: isPrefix
                        ? l10n.mnemonicWalletAccountCreationVanityPrefix
                        : l10n.mnemonicWalletAccountCreationVanitySuffix,
                  ),
                ),
              ),
          ],
        ),
        Semantics(
          liveRegion: error != null,
          child: Text(
            error ?? helper,
            style: theme.textTheme.bodySmall?.copyWith(
              color: error == null
                  ? theme.colorScheme.onSurfaceVariant
                  : theme.colorScheme.error,
            ),
          ),
        ),
        if (estimate
            case VanitySearchEstimate(
              medianSeconds: final median?,
              percentile95Seconds: final percentile95?,
            )
            when error == null && median.isFinite && percentile95.isFinite)
          Text(
            l10n.mnemonicWalletAccountCreationVanityTime(
              _formatDuration(l10n, median),
              _formatDuration(l10n, percentile95),
            ),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }

  static String _formatDuration(AppLocalizations l10n, double seconds) {
    final (unit, value) = switch (seconds) {
      < 60 => ('seconds', seconds),
      < 3600 => ('minutes', seconds / 60),
      < 86400 => ('hours', seconds / 3600),
      < 31557600 => ('days', seconds / 86400),
      _ => ('years', seconds / 31557600),
    };
    final formatted = value >= _scientificNotationThreshold || value < 0.01
        ? value.toStringAsExponential(1)
        : NumberFormat.decimalPatternDigits(
            locale: l10n.localeName,
            decimalDigits: value < 1
                ? 2
                : value < 10
                ? 1
                : 0,
          ).format(value);
    return l10n.mnemonicWalletAccountCreationVanityDuration(unit, formatted);
  }
}
