import 'package:application/application.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import 'mnemonic_wallet_account_creation_view_model.dart';

class MnemonicVanityPatternFields extends ConsumerWidget {
  const MnemonicVanityPatternFields({super.key});

  static const _fieldSpacing = 12.0;
  static const _helperSpacing = 4.0;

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
    final formatted = formatVanitySearchEstimate(l10n, estimate);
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
            error ??
                formatted.attempts ??
                l10n.mnemonicWalletAccountCreationVanityHint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: error == null
                  ? theme.colorScheme.onSurfaceVariant
                  : theme.colorScheme.error,
            ),
          ),
        ),
        if (formatted.time case final time? when error == null)
          Text(
            time,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}
