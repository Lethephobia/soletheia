import 'package:material_ui/material_ui.dart';

import '../clipboard.dart';
import '../l10n.dart';

class CopyableAddress extends StatelessWidget {
  const CopyableAddress({
    super.key,
    required this.address,
    required this.copyTooltip,
    required this.copiedMessage,
  });

  final String address;
  final String copyTooltip;
  final String copiedMessage;

  @override
  Widget build(BuildContext context) {
    return CopyableValue(
      value: address,
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      copyTooltip: copyTooltip,
      copiedMessage: copiedMessage,
      copyFailureMessage: AppLocalizations.of(context).addressCopyError,
    );
  }
}
