import 'package:application/program.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../program.dart';
import '../../responsive.dart';
import '../../view/program_idl_reference.dart';

class ProgramIdlReferenceShell extends ConsumerStatefulWidget {
  const ProgramIdlReferenceShell({
    super.key,
    required this.programId,
    required this.category,
    required this.entry,
    required this.navigator,
  });

  final String programId;
  final ProgramIdlCategory? category;
  final ProgramIdlEntryId? entry;
  final Widget navigator;

  @override
  ConsumerState<ProgramIdlReferenceShell> createState() {
    return _ProgramIdlReferenceShellState();
  }
}

class _ProgramIdlReferenceShellState
    extends ConsumerState<ProgramIdlReferenceShell> {
  @override
  void didUpdateWidget(ProgramIdlReferenceShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    final category = widget.category;
    if (category != null && category != oldWidget.category) {
      DefaultTabController.of(context).index = category.index;
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = PaneBreakpoint.of(context).isAtLeast(Bp.expanded);
    final l10n = AppLocalizations.of(context);
    final result = ref.watch(programIdlViewModelProvider(widget.programId));
    return Scaffold(
      appBar: wide
          ? ProgramIdlReferenceAppBar(programId: widget.programId)
          : null,
      body: Column(
        children: [
          if (result.hasError)
            LinearProgressIndicator(semanticsLabel: l10n.programIdlRetrying),
          Expanded(
            child: wide
                ? ListDetailPanes(
                    list: ProgramIdlReferenceView(
                      programId: widget.programId,
                      selectedCategory: widget.category,
                      selectedEntry: widget.entry,
                    ),
                    navigator: widget.navigator,
                  )
                : widget.navigator,
          ),
        ],
      ),
    );
  }
}
