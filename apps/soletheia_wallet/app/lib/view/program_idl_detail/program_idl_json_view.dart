import 'package:application/program.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../program.dart';
import '../../responsive.dart';
import 'program_idl_json_lines.dart';

class ProgramIdlJsonView extends ConsumerWidget {
  const ProgramIdlJsonView({super.key, required this.programId});

  static const _padding = EdgeInsets.all(16);
  final String programId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(programIdlViewModelProvider(programId));
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.programIdlJson),
        actions: [
          if (result.value?.json case final document?)
            IconButton(
              tooltip: l10n.programIdlCopyJson,
              icon: const Icon(Icons.copy),
              onPressed: () => _copy(context, document),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (result.hasError)
              LinearProgressIndicator(semanticsLabel: l10n.programIdlRetrying),
            Expanded(
              child: switch (result) {
                AsyncLoading() => const Center(
                  child: CircularProgressIndicator(),
                ),
                AsyncError(value: null) => const SizedBox.shrink(),
                AsyncData(value: null) => Center(
                  child: Text(l10n.programIdlUnavailable),
                ),
                AsyncData(value: final idl?) ||
                AsyncError(value: final idl?) => DetailSelectionArea(
                  child: CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: _padding,
                        sliver: ProgramIdlJsonLines(document: idl.json),
                      ),
                    ],
                  ),
                ),
              },
            ),
          ],
        ),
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
