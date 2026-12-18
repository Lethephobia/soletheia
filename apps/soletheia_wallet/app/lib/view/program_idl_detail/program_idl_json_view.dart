import 'package:application/program.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../program.dart';
import '../../responsive.dart';
import 'program_idl_json_lines.dart';
import 'program_idl_json_view_model.dart';
import 'program_idl_scaffold.dart';

class ProgramIdlJsonView extends ConsumerWidget {
  const ProgramIdlJsonView({
    super.key,
    required this.programId,
    this.isFullscreen = false,
  });

  static const _padding = EdgeInsets.all(16);
  static const _radius = BorderRadius.all(Radius.circular(12));
  static const _contentPadding = EdgeInsetsDirectional.fromSTEB(12, 4, 4, 8);
  static const _textPadding = EdgeInsets.only(top: 8);
  final String programId;
  final bool isFullscreen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(programIdlViewModelProvider(programId));
    final l10n = AppLocalizations.of(context);
    final body = switch (result) {
      AsyncLoading() => const Center(child: CircularProgressIndicator()),
      AsyncError(value: null) => const SizedBox.shrink(),
      AsyncData(value: null) => Center(child: Text(l10n.programIdlUnavailable)),
      AsyncData(value: final idl?) ||
      AsyncError(value: final idl?) => _document(context, ref, idl.json),
    };
    if (!isFullscreen) {
      return ProgramIdlScaffold(title: l10n.programIdlJson, body: body);
    }
    return Scaffold(
      appBar: AppBar(title: Text(l10n.programIdlJson)),
      body: SafeArea(
        child: Column(
          children: [
            if (result.hasError)
              LinearProgressIndicator(semanticsLabel: l10n.programIdlRetrying),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }

  Widget _document(
    BuildContext context,
    WidgetRef ref,
    ProgramIdlJson document,
  ) {
    final result = ref.watch(programIdlJsonViewModelProvider(document));
    final List<String> content;
    switch (result) {
      case AsyncLoading() || AsyncError(retrying: true):
        return Center(
          child: CircularProgressIndicator(
            semanticsLabel: AppLocalizations.of(context)
                .programIdlJsonFormatting,
          ),
        );
      case AsyncError():
        content = [document.value];
      case AsyncData(:final value):
        content = value;
    }

    final lines = SliverCrossAxisExpanded(
      flex: 1,
      sliver: SliverPadding(
        padding: _textPadding,
        sliver: ProgramIdlJsonLines(lines: content),
      ),
    );
    final copyButton = SliverConstrainedCrossAxis(
      maxExtent: kMinInteractiveDimension,
      sliver: SliverToBoxAdapter(
        child: Material(
          type: MaterialType.transparency,
          child: IconButton(
            tooltip: AppLocalizations.of(context).programIdlCopyJson,
            icon: const Icon(Icons.copy),
            onPressed: () => _copy(context, document),
          ),
        ),
      ),
    );
    return DetailSelectionArea(
      child: CustomScrollView(
        primary: false,
        scrollBehavior: ScrollConfiguration.of(context)
            .copyWith(scrollbars: false),
        slivers: [
          SliverPadding(
            padding: _padding,
            sliver: DecoratedSliver(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerLowest,
                borderRadius: _radius,
              ),
              sliver: SliverPadding(
                padding: _contentPadding,
                sliver: SliverCrossAxisGroup(slivers: [lines, copyButton]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _copy(BuildContext context, ProgramIdlJson document) async {
    final l10n = AppLocalizations.of(context);
    var message = l10n.programIdlJsonCopied;
    try {
      await Clipboard.setData(ClipboardData(text: document.value));
    } on PlatformException {
      message = l10n.programIdlCopyJsonFailure;
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }
}
