import 'package:application/application.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';

class SecretExportMenuButton extends StatefulWidget {
  const SecretExportMenuButton({
    super.key,
    required this.label,
    required this.dialogTitle,
    required this.export,
    this.additionalItems = const [],
  });

  final String label;
  final String dialogTitle;
  final Future<String> Function()? export;
  final List<Widget> additionalItems;

  @override
  State<SecretExportMenuButton> createState() => _SecretExportMenuButtonState();
}

class _SecretExportMenuButtonState extends State<SecretExportMenuButton> {
  static const _maxWidth = 480.0;
  bool _exporting = false;

  Future<void> _export() async {
    final export = widget.export;
    if (_exporting || export == null) return;
    final router = GoRouter.of(context);
    final location = router.state.uri;
    bool canShowResult() {
      return widget.export != null &&
          ModalRoute.of(context)?.isCurrent == true &&
          router.state.uri == location;
    }

    setState(() => _exporting = true);
    try {
      final value = await export();
      if (!mounted || !canShowResult()) return;
      final title = widget.dialogTitle;
      await showDialog<void>(
        context: context,
        builder: (context) {
          return AlertDialog(
            constraints: const BoxConstraints(maxWidth: _maxWidth),
            title: Text(title),
            scrollable: true,
            content: SelectableText(value),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(MaterialLocalizations.of(context).closeButtonLabel),
              ),
            ],
          );
        },
      );
    } on SecretExportException catch (error) {
      if (!mounted || !canShowResult()) return;
      final l10n = AppLocalizations.of(context);
      final message = switch (error) {
        SecretExportNotFoundException() => l10n.secretExportNotFound,
        SecretExportInvalidRecordException() => l10n.secretExportInvalidRecord,
        SecretExportStorageException(:final status) =>
          l10n.secretExportKeychainFailure(status),
        SecretExportUnsupportedException() => l10n.secretExportUnsupported,
        SecretExportCanceledException() => null,
      };
      if (message == null) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MenuAnchor(
      menuChildren: [
        MenuItemButton(
          leadingIcon: const Icon(Icons.key_outlined),
          onPressed: widget.export == null || _exporting ? null : _export,
          child: Text(widget.label),
        ),
        ...widget.additionalItems,
      ],
      builder: (context, controller, _) {
        return IconButton(
          tooltip: MaterialLocalizations.of(context).moreButtonTooltip,
          icon: const Icon(Icons.more_vert),
          onPressed: _exporting
              ? null
              : () {
                  if (controller.isOpen) {
                    controller.close();
                  } else {
                    controller.open();
                  }
                },
        );
      },
    );
  }
}
