import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n.dart';

class MetadataUriLink extends StatefulWidget {
  const MetadataUriLink(this.uri, {super.key});

  final Uri uri;

  @override
  State<MetadataUriLink> createState() => _MetadataUriLinkState();
}

class _MetadataUriLinkState extends State<MetadataUriLink> {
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

  @override
  Widget build(BuildContext context) {
    final text = widget.uri.toString();
    return FutureBuilder<bool>(
      future: _canOpen,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done ||
            snapshot.data != true) {
          return Text(text);
        }
        final primary = Theme.of(context).colorScheme.primary;
        return Semantics(
          link: true,
          child: InkWell(
            onTap: _open,
            mouseCursor: SystemMouseCursors.click,
            child: Text(
              text,
              style: TextStyle(
                color: primary,
                decoration: TextDecoration.underline,
                decorationColor: primary,
              ),
            ),
          ),
        );
      },
    );
  }
}
