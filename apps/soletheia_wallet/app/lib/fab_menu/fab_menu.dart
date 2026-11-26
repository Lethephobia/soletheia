import 'package:material_ui/material_ui.dart';

/// An icon-only FAB that opens related actions above the button.
class FabMenu extends StatefulWidget {
  const FabMenu({super.key, required this.tooltip, required this.actions});

  final String tooltip;
  final List<({String label, IconData icon, VoidCallback onPressed})> actions;

  @override
  State<FabMenu> createState() => _FabMenuState();
}

class _FabMenuState extends State<FabMenu> {
  static const _buttonSpacing = 8.0;
  static const _actionSpacing = 4.0;
  static const _actionHeight = 56.0;
  static const _iconLabelSpacing = 8.0;
  static const _actionPadding = EdgeInsets.symmetric(horizontal: 24);
  static const _closedSize = 80.0;
  static const _openSize = 56.0;
  static const _closedShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(20)),
  );
  static const _openShape = CircleBorder();
  static const _addIconSize = 28.0;
  static const _closeIconSize = 20.0;
  final _controller = MenuController();
  final _focus = FocusNode();
  bool _expanded = false;

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return BackButtonListener(
      onBackButtonPressed: () async {
        if (!_controller.isOpen) return false;
        _controller.close();
        return true;
      },
      child: MenuAnchor(
        controller: _controller,
        childFocusNode: _focus,
        consumeOutsideTap: true,
        animated: true,
        onAnimationStatusChanged: (status) {
          final expanded = status.isForwardOrCompleted;
          if (_expanded != expanded) setState(() => _expanded = expanded);
        },
        reservedPadding: const EdgeInsets.all(kFloatingActionButtonMargin),
        alignmentOffset: const Offset(0, _buttonSpacing),
        style: const MenuStyle(
          alignment: AlignmentDirectional.bottomEnd,
          elevation: WidgetStatePropertyAll(0),
          backgroundColor: WidgetStatePropertyAll(Colors.transparent),
          padding: WidgetStatePropertyAll(
            EdgeInsetsDirectional.only(end: kFloatingActionButtonMargin),
          ),
          shape: WidgetStatePropertyAll(RoundedRectangleBorder()),
        ),
        menuChildren: [
          for (final (index, action) in widget.actions.indexed)
            Padding(
              padding: EdgeInsets.only(top: index == 0 ? 0 : _actionSpacing),
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: IntrinsicWidth(
                  child: MenuItemButton(
                    style: MenuItemButton.styleFrom(
                      minimumSize: const Size(0, _actionHeight),
                      padding: _actionPadding,
                      textStyle: Theme.of(context).textTheme.titleMedium,
                      shape: const StadiumBorder(),
                      backgroundColor: colors.primaryContainer,
                      foregroundColor: colors.onPrimaryContainer,
                      iconColor: colors.onPrimaryContainer,
                    ),
                    onPressed: action.onPressed,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: _iconLabelSpacing,
                      children: [
                        Icon(action.icon, size: 24),
                        Text(action.label),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
        builder: (context, controller, _) {
          final open = _expanded;
          final size = open ? _openSize : _closedSize;
          return AnimatedContainer(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : kThemeAnimationDuration,
            curve: Curves.easeInOut,
            width: size,
            height: size,
            child: FloatingActionButton(
              heroTag: null,
              shape: open ? _openShape : _closedShape,
              backgroundColor: open ? colors.primary : colors.primaryContainer,
              foregroundColor: open
                  ? colors.onPrimary
                  : colors.onPrimaryContainer,
              focusNode: _focus,
              tooltip: open
                  ? MaterialLocalizations.of(context).closeButtonTooltip
                  : widget.tooltip,
              onPressed: open ? controller.close : controller.open,
              child: open
                  ? const Icon(Icons.close, size: _closeIconSize)
                  : const Icon(Icons.add, size: _addIconSize),
            ),
          );
        },
      ),
    );
  }
}
