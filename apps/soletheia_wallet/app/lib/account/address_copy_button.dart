import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';

class AddressCopyButton extends StatelessWidget {
  const AddressCopyButton({
    super.key,
    required this.address,
    required this.tooltip,
    required this.copiedMessage,
  });

  final String address;
  final String tooltip;
  final String copiedMessage;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      icon: const Icon(Icons.copy),
      onPressed: () async {
        final l10n = AppLocalizations.of(context);
        var message = copiedMessage;
        try {
          await Clipboard.setData(ClipboardData(text: address));
        } on PlatformException {
          message = l10n.addressCopyError;
        }
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(message)));
        }
      },
    );
  }
}
