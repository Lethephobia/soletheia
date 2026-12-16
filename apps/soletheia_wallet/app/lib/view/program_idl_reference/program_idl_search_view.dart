import 'package:application/program.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../responsive.dart';
import 'program_idl_search_suggestions.dart';

class ProgramIdlSearchView extends StatelessWidget {
  const ProgramIdlSearchView({
    super.key,
    required this.programId,
    required this.controller,
    required this.anchor,
    required this.onDismiss,
    required this.onSelected,
  });

  final String programId;
  final TextEditingController controller;
  final Rect anchor;
  final VoidCallback onDismiss;
  final ValueChanged<ProgramIdlSearch> onSelected;

  @override
  Widget build(BuildContext context) {
    // The portal inherits the pane's consumed SafeArea and keyboard insets.
    return MediaQuery.fromView(
      view: View.of(context),
      child: CallbackShortcuts(
        bindings: {const SingleActivator(LogicalKeyboardKey.escape): onDismiss},
        // Tooltips must target an overlay in the search portal's render tree,
        // not the nested navigator that owns the original search bar.
        child: Overlay.wrap(
          child: FocusScope(
            child: Builder(builder: _content),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final compact = Bp.of(context) == Bp.compact;
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final suggestions = SingleChildScrollView(
      primary: false,
      child: ValueListenableBuilder(
        valueListenable: controller,
        builder: (context, value, _) {
          return ProgramIdlSearchSuggestions(
            programId: programId,
            query: value.text.trim(),
            onSelected: onSelected,
          );
        },
      ),
    );
    final search = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: compact ? 8 : 2,
      children: [
        SearchBar(
          controller: controller,
          autoFocus: true,
          hintText: l10n.programIdlSearch,
          backgroundColor: WidgetStatePropertyAll(colors.surfaceContainerHigh),
          elevation: const WidgetStatePropertyAll(0),
          leading: BackButton(onPressed: onDismiss),
          trailing: [
            ValueListenableBuilder(
              valueListenable: controller,
              builder: (context, value, _) {
                if (value.text.isEmpty) return const SizedBox.shrink();
                return IconButton(
                  tooltip: l10n.programIdlClearSearch,
                  icon: const Icon(Icons.close),
                  onPressed: controller.clear,
                );
              },
            ),
          ],
          textInputAction: TextInputAction.search,
          onSubmitted: (text) =>
              onSelected(ProgramIdlSearch.query(text.trim())),
        ),
        Flexible(
          child: compact
              ? suggestions
              : ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  // Keep the underlying tab labels out of the gaps when scrolling.
                  child: ColoredBox(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    child: suggestions,
                  ),
                ),
        ),
      ],
    );
    if (compact) {
      return SizedBox.expand(
        child: Material(
          color: colors.surfaceContainerLow,
          child: SafeArea(
            minimum: EdgeInsets.fromLTRB(12, 12, 12, keyboard),
            child: search,
          ),
        ),
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        ModalBarrier(
          onDismiss: onDismiss,
          semanticsLabel: MaterialLocalizations.of(context)
              .modalBarrierDismissLabel,
        ),
        Positioned(
          left: anchor.left,
          top: anchor.top,
          width: anchor.width,
          bottom: keyboard,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 2 / 3,
              ),
              child: search,
            ),
          ),
        ),
      ],
    );
  }
}
