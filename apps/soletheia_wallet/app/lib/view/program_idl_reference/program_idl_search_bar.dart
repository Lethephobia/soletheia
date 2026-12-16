import 'package:application/program.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../routing/program_idl_reference.dart';
import 'program_idl_reference_view_model.dart';
import 'program_idl_search_history_view_model.dart';
import 'program_idl_search_view.dart';

class ProgramIdlSearchBar extends ConsumerStatefulWidget {
  const ProgramIdlSearchBar({super.key, required this.programId});

  final String programId;

  @override
  ConsumerState<ProgramIdlSearchBar> createState() {
    return _ProgramIdlSearchBarState();
  }
}

class _ProgramIdlSearchBarState extends ConsumerState<ProgramIdlSearchBar> {
  final _controller = TextEditingController();
  final _overlay = OverlayPortalController();

  @override
  void initState() {
    super.initState();
    _controller.text = ref.read(
      programIdlReferenceViewModelProvider(widget.programId),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = programIdlReferenceViewModelProvider(widget.programId);
    final query = ref.watch(provider);
    final l10n = AppLocalizations.of(context);
    return PopScope<void>(
      canPop: !_overlay.isShowing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _overlay.isShowing) _dismiss();
      },
      child: OverlayPortal.overlayChildLayoutBuilder(
        controller: _overlay,
        overlayLocation: OverlayChildLocation.rootOverlay,
        overlayChildBuilder: (context, info) {
          return ProgramIdlSearchView(
            programId: widget.programId,
            controller: _controller,
            anchor: MatrixUtils.transformRect(
              info.childPaintTransform,
              Offset.zero & info.childSize,
            ),
            onDismiss: _dismiss,
            onSelected: _select,
          );
        },
        child: Visibility(
          visible: !_overlay.isShowing,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: SearchBar(
            controller: _controller,
            constraints: const BoxConstraints(maxWidth: 720, minHeight: 56),
            backgroundColor: WidgetStatePropertyAll(
              Theme.of(context).colorScheme.surfaceContainerHighest,
            ),
            padding: const WidgetStatePropertyAll(
              EdgeInsets.symmetric(horizontal: 16),
            ),
            hintText: l10n.programIdlSearch,
            leading: const Icon(Icons.search),
            trailing: [
              if (query.isNotEmpty)
                IconButton(
                  tooltip: l10n.programIdlClearSearch,
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    _controller.clear();
                    ref.read(provider.notifier).search('');
                  },
                ),
            ],
            textInputAction: TextInputAction.search,
            onTap: _open,
            onChanged: (_) => _open(),
            onSubmitted: (text) => _select(ProgramIdlSearch.query(text.trim())),
          ),
        ),
      ),
    );
  }

  void _open() {
    setState(_overlay.show);
  }

  void _dismiss() {
    _controller.text = ref.read(
      programIdlReferenceViewModelProvider(widget.programId),
    );
    setState(_overlay.hide);
  }

  Future<void> _select(ProgramIdlSearch search) async {
    final filter = search is ProgramIdlSearchQuery ? search.text : '';
    ref
        .read(programIdlReferenceViewModelProvider(widget.programId).notifier)
        .search(filter);
    _dismiss();
    if (search case ProgramIdlSearchEntry(:final category, :final id)) {
      DefaultTabController.of(context).index = category.index;
      ProgramIdlEntryRoute.fromId(category, id).open(context);
    } else if (filter.isEmpty) {
      return;
    }

    try {
      await ref
          .read(
            programIdlSearchHistoryViewModelProvider(widget.programId).notifier,
          )
          .record(search);
    } on Exception {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).programIdlSearchHistoryError,
          ),
        ),
      );
    }
  }
}
