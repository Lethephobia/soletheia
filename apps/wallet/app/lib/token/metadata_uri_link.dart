import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n.dart';
import '../responsive.dart';
import 'metadata_uri_clipper.dart';

class MetadataUriLink extends StatefulWidget {
  const MetadataUriLink(this.uri, {super.key}) : label = null, icon = null;

  const MetadataUriLink.button(
    this.uri, {
    super.key,
    required String this.label,
    required Widget this.icon,
  });

  final Uri uri;
  final String? label;
  final Widget? icon;

  @override
  State<MetadataUriLink> createState() => _MetadataUriLinkState();
}

class _MetadataUriLinkState extends State<MetadataUriLink> {
  static const _highlightPadding = EdgeInsets.fromLTRB(4, 0, 4, 2);
  static const _sheetMinimumPadding = EdgeInsets.only(bottom: 16);

  final _textKey = GlobalKey();
  late Future<bool> _canOpen;

  @override
  void initState() {
    super.initState();
    _canOpen = _canOpenUri();
  }

  @override
  void didUpdateWidget(MetadataUriLink oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.uri != widget.uri) _canOpen = _canOpenUri();
  }

  Future<bool> _canOpenUri() async {
    final uri = widget.uri;
    if (uri.host.isEmpty) return false;
    return switch (uri.scheme) {
      'http' || 'https' || 'ipfs' || 'ar' => canLaunchUrl(uri),
      _ => false,
    };
  }

  Future<void> _open() async {
    try {
      if (await launchUrl(widget.uri, mode: LaunchMode.externalApplication)) {
        return;
      }
    } on PlatformException {
      // The system handler may no longer be available.
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).metadataLinkOpenFailure),
      ),
    );
  }

  Future<void> _copy(String url) async {
    final l10n = AppLocalizations.of(context);
    var message = l10n.metadataLinkUrlCopied;
    try {
      await Clipboard.setData(ClipboardData(text: url));
    } on PlatformException {
      message = l10n.metadataLinkCopyFailure;
    }
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _openSheet(String url) async {
    final copy = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          top: false,
          minimum: _sheetMinimumPadding,
          child: ListTile(
            leading: const Icon(Icons.copy),
            title: Text(AppLocalizations.of(context).metadataLinkCopyUrl),
            onTap: () => Navigator.pop(context, true),
          ),
        );
      },
    );
    if (mounted && copy == true) await _copy(url);
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.uri.toString();
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: MenuAnchor(
        key: ValueKey(widget.uri),
        consumeOutsideTap: true,
        menuChildren: [
          MenuItemButton(
            leadingIcon: const Icon(Icons.copy),
            onPressed: () => _copy(text),
            child: Text(AppLocalizations.of(context).metadataLinkCopyUrl),
          ),
        ],
        builder: (context, controller, child) {
          final gestures = GestureDetector(
            onSecondaryTapUp: (details) {
              controller.open(position: details.localPosition);
            },
            child: GestureDetector(
              supportedDevices: const {
                PointerDeviceKind.touch,
                PointerDeviceKind.stylus,
                PointerDeviceKind.invertedStylus,
              },
              onLongPressStart: (details) {
                if (Bp.of(context) == Bp.compact) {
                  _openSheet(text);
                } else {
                  controller.open(position: details.localPosition);
                }
              },
              child: child,
            ),
          );
          if (widget.label != null) return gestures;
          return ClipPath(
            clipper: MetadataUriClipper(_textKey, _highlightPadding),
            child: gestures,
          );
        },
        child: FutureBuilder<bool>(
          future: _canOpen,
          builder: (context, snapshot) {
            final canOpen =
                snapshot.connectionState == ConnectionState.done &&
                snapshot.data == true;
            if (widget.label case final label?) {
              return Tooltip(
                message: text,
                triggerMode: TooltipTriggerMode.manual,
                child: TextButton.icon(
                  onPressed: canOpen ? _open : null,
                  icon: widget.icon,
                  label: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              );
            }
            final primary = Theme.of(context).colorScheme.primary;
            final label = Padding(
              padding: _highlightPadding,
              child: Text(
                text,
                key: _textKey,
                textWidthBasis: TextWidthBasis.longestLine,
                style: canOpen
                    ? TextStyle(
                        color: primary,
                        decoration: TextDecoration.underline,
                        decorationColor: primary,
                      )
                    : null,
              ),
            );
            if (!canOpen) return label;
            return Semantics(
              link: true,
              child: Material(
                type: MaterialType.transparency,
                textStyle: DefaultTextStyle.of(context).style,
                child: InkWell(
                  onTap: _open,
                  mouseCursor: SystemMouseCursors.click,
                  child: label,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
