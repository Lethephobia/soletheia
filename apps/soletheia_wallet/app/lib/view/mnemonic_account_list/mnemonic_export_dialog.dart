import 'package:application/mnemonic.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../clipboard.dart';
import '../../l10n.dart';

class MnemonicExportDialog extends ConsumerWidget {
  const MnemonicExportDialog({super.key, required this.mnemonic});

  static const _maxWidth = 480.0;
  static const _clipboardLifetime = Duration(seconds: 60);
  static const _spacing = 8.0;

  final Mnemonic mnemonic;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    return AlertDialog(
      constraints: const BoxConstraints(maxWidth: _maxWidth),
      title: Text(l10n.mnemonicExportTitle),
      scrollable: true,
      content: Wrap(
        spacing: _spacing,
        runSpacing: _spacing,
        children: [
          for (final (index, word) in mnemonic.words.indexed)
            Chip(avatar: Text('${index + 1}.'), label: Text(word)),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () async {
            final messenger = ScaffoldMessenger.of(context);
            try {
              await ref
                  .read(secureClipboardProvider)
                  .copy(
                    mnemonic.words.join(' '),
                    expiresIn: _clipboardLifetime,
                  );
            } on Exception {
              if (context.mounted) {
                messenger.showSnackBar(
                  SnackBar(content: Text(l10n.mnemonicCopyFailure)),
                );
              }
              return;
            }
            if (context.mounted) {
              messenger.showSnackBar(
                SnackBar(content: Text(l10n.mnemonicCopySuccess)),
              );
            }
          },
          child: Text(material.copyButtonLabel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(material.closeButtonLabel),
        ),
      ],
    );
  }
}
