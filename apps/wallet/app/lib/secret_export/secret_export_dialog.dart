import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../clipboard.dart';
import '../responsive.dart';

class SecretExportDialog extends ConsumerStatefulWidget {
  const SecretExportDialog({
    super.key,
    required this.title,
    required this.showLabel,
    required this.hideLabel,
    required this.contentBuilder,
    this.contentColor,
    this.supportingContent,
    required this.copyText,
    required this.copySuccess,
    required this.copyFailure,
  });

  final String title;
  final String showLabel;
  final String hideLabel;
  final Widget Function(bool visible) contentBuilder;
  final Color? contentColor;
  final Widget? supportingContent;
  final String copyText;
  final String copySuccess;
  final String copyFailure;

  @override
  ConsumerState<SecretExportDialog> createState() => _SecretExportDialogState();
}

class _SecretExportDialogState extends ConsumerState<SecretExportDialog>
    with WidgetsBindingObserver {
  static const _supportingSpacing = 12.0;
  static const _clipboardLifetime = Duration(seconds: 60);
  static const _surfaceRadius = BorderRadius.all(Radius.circular(12));
  static const _compactInset = EdgeInsets.all(24);
  static const _compactSurfacePadding = EdgeInsets.all(12);
  static const _surfacePadding = EdgeInsets.all(16);

  bool _visible = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _visible) {
      setState(() => _visible = false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final compact = Bp.of(context) == Bp.compact;
    final material = MaterialLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return ScaffoldMessenger(
      child: Builder(
        builder: (context) {
          return Stack(
            children: [
              AlertDialog(
                insetPadding: compact ? _compactInset : null,
                title: Row(
                  children: [
                    Expanded(child: Text(widget.title)),
                    IconButtonTheme(
                      data: const IconButtonThemeData(
                        variant: StyleVariant.material3Expressive,
                      ),
                      child: IconButton.filledTonal(
                        tooltip: _visible ? widget.hideLabel : widget.showLabel,
                        color: _visible
                            ? colors.onSecondary
                            : colors.onSecondaryContainer,
                        icon: const Icon(Icons.visibility_off_outlined),
                        selectedIcon: const Icon(Icons.visibility),
                        isSelected: _visible,
                        onPressed: () => setState(() => _visible = !_visible),
                      ),
                    ),
                  ],
                ),
                content: SizedBox(
                  width: DialogTheme.of(context).constraints?.maxWidth,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Material(
                          color:
                              widget.contentColor ??
                              colors.surfaceContainerHighest,
                          borderRadius: _surfaceRadius,
                          child: Padding(
                            padding: compact
                                ? _compactSurfacePadding
                                : _surfacePadding,
                            child: widget.contentBuilder(_visible),
                          ),
                        ),
                        if (widget.supportingContent
                            case final supporting?) ...[
                          const SizedBox(height: _supportingSpacing),
                          supporting,
                        ],
                      ],
                    ),
                  ),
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
                            .copy(
                              widget.copyText,
                              expiresIn: _clipboardLifetime,
                            );
                      } on Exception {
                        if (context.mounted) {
                          messenger.showSnackBar(
                            SnackBar(content: Text(widget.copyFailure)),
                          );
                        }
                        return;
                      }
                      if (context.mounted) {
                        messenger.showSnackBar(
                          SnackBar(content: Text(widget.copySuccess)),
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
