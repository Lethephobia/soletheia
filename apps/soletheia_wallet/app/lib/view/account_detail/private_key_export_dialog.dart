import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';

class PrivateKeyExportDialog extends StatelessWidget {
  const PrivateKeyExportDialog({super.key, required this.value});

  static const _maxWidth = 480.0;
  final String value;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      constraints: const BoxConstraints(maxWidth: _maxWidth),
      title: Text(AppLocalizations.of(context).privateKeyExportTitle),
      scrollable: true,
      content: SelectableText(value),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).closeButtonLabel),
        ),
      ],
    );
  }
}
