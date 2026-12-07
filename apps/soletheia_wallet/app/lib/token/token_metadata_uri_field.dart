import 'package:application/token.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';
import '../responsive/detail_selection_area.dart';
import 'metadata_uri_link.dart';
import 'token_detail_field.dart';
import 'token_metadata_view_model.dart';

class TokenMetadataUriField extends ConsumerWidget {
  const TokenMetadataUriField(this.uri, {super.key});

  final TokenMetadataUri uri;

  static const _spacing = 8.0;
  static const _radius = BorderRadius.all(Radius.circular(12));
  static const _padding = EdgeInsetsDirectional.fromSTEB(12, 4, 4, 8);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tokenMetadataViewModelProvider(uri));
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return TokenDetailField(
      label: l10n.tokenMetadataUri,
      value: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: _spacing,
        children: [
          MetadataUriLink(uri.value),
          if (state.isRetrying)
            LinearProgressIndicator(semanticsLabel: l10n.tokenMetadataRetrying),
          if (state.metadata?.json case final document?)
            Material(
              color: theme.colorScheme.surfaceContainerLowest,
              borderRadius: _radius,
              child: Padding(
                padding: _padding,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: _spacing),
                        child: DetailSelectionArea(
                          child: Text(
                            document.format(),
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontFamily: 'Menlo',
                              fontFamilyFallback: const ['monospace'],
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.tokenMetadataCopyJson,
                      icon: const Icon(Icons.copy),
                      onPressed: () => _copy(context, document),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _copy(BuildContext context, TokenMetadataJson document) async {
    final l10n = AppLocalizations.of(context);
    var message = l10n.tokenMetadataJsonCopied;
    try {
      await Clipboard.setData(ClipboardData(text: document.value));
    } on PlatformException {
      message = l10n.tokenMetadataCopyJsonFailure;
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }
}
