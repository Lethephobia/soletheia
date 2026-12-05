import 'package:material_ui/material_ui.dart';

import '../../clipboard.dart';
import '../../l10n.dart';
import '../../token.dart';

class MintEncodedField extends StatelessWidget {
  const MintEncodedField({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TokenDetailField(
      label: label,
      value: CopyableValue(
        value: value,
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        copyTooltip: l10n.mintExtensionCopyEncodedValue(label),
        copiedMessage: l10n.mintExtensionEncodedValueCopied,
        copyFailureMessage: l10n.mintExtensionCopyEncodedValueError,
      ),
    );
  }
}
