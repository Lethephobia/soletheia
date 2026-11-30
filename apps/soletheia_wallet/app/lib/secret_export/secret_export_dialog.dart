import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../clipboard.dart';
import '../responsive.dart';

class SecretExportDialog extends ConsumerWidget {
  const SecretExportDialog({
    super.key,
    required this.title,
    required this.content,
    this.contentColor,
    this.supportingContent,
    required this.copyText,
    required this.copySuccess,
    required this.copyFailure,
  });

  static const _supportingSpacing = 12.0;
  static const _maxWidth = 480.0;
  static const _clipboardLifetime = Duration(seconds: 60);
  static const _surfaceRadius = BorderRadius.all(Radius.circular(12));
  static const _compactInset = EdgeInsets.all(24);
  static const _compactSurfacePadding = EdgeInsets.all(12);
  static const _surfacePadding = EdgeInsets.all(16);

  final String title;
  final Widget content;
  final Color? contentColor;
  final Widget? supportingContent;
  final String copyText;
  final String copySuccess;
  final String copyFailure;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final compact = Bp.of(context) == Bp.compact;
    final material = MaterialLocalizations.of(context);
    return ScaffoldMessenger(
      child: Builder(
        builder: (context) {
          return Stack(
            children: [
              AlertDialog(
                insetPadding: compact ? _compactInset : null,
                constraints: const BoxConstraints(maxWidth: _maxWidth),
                title: Text(title),
                scrollable: true,
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Material(
                      color:
                          contentColor ??
                          Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: _surfaceRadius,
                      child: Padding(
                        padding: compact
                            ? _compactSurfacePadding
                            : _surfacePadding,
                        child: content,
                      ),
                    ),
                    if (supportingContent case final supporting?) ...[
                      const SizedBox(height: _supportingSpacing),
                      supporting,
                    ],
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(material.closeButtonLabel),
                  ),
                  TextButton(
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      try {
                        await ref
                            .read(secureClipboardProvider)
                            .copy(copyText, expiresIn: _clipboardLifetime);
                      } on Exception {
                        if (context.mounted) {
                          messenger.showSnackBar(
                            SnackBar(content: Text(copyFailure)),
                          );
                        }
                        return;
                      }
                      if (context.mounted) {
                        messenger.showSnackBar(
                          SnackBar(content: Text(copySuccess)),
                        );
                      }
                    },
                    child: Text(material.copyButtonLabel),
                  ),
                ],
              ),
              const Positioned.fill(
                child: IgnorePointer(
                  child: Scaffold(backgroundColor: Colors.transparent),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
