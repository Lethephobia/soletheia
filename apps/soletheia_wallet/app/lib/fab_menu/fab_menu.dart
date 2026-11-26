import 'package:material_ui/material_ui.dart';

import '../responsive.dart';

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
  static const _compactFab = (size: 56.0, radius: 16.0, iconSize: 24.0);
  static const _mediumFab = (size: 80.0, radius: 20.0, iconSize: 28.0);
  static const _largeFab = (size: 96.0, radius: 28.0, iconSize: 36.0);
  static const _largeMargin = 24.0;
  static const _openSize = 56.0;
  static const _openShape = CircleBorder();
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
    final breakpoint = Bp.of(context);
    final closedFab = switch (breakpoint) {
      Bp.compact => _compactFab,
      Bp.medium || Bp.expanded => _mediumFab,
      Bp.large || Bp.extraLarge => _largeFab,
    };
    final margin = breakpoint.isAtLeast(Bp.large)
        ? _largeMargin
        : kFloatingActionButtonMargin;
    final extraMargin = margin - kFloatingActionButtonMargin;
    return BackButtonListener(
      onBackButtonPressed: () async {
        if (!_controller.isOpen) return false;
        _controller.close();
        return true;
      },
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          end: extraMargin,
          bottom: extraMargin,
        ),
        child: MenuAnchor(
          controller: _controller,
          childFocusNode: _focus,
          consumeOutsideTap: true,
          animated: true,
          onAnimationStatusChanged: (status) {
            final expanded = status.isForwardOrCompleted;
            if (_expanded != expanded) setState(() => _expanded = expanded);
          },
          reservedPadding: EdgeInsets.all(margin),
          alignmentOffset: const Offset(0, _buttonSpacing),
          style: MenuStyle(
            alignment: AlignmentDirectional.bottomEnd,
            elevation: const WidgetStatePropertyAll(0),
            backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
            padding: WidgetStatePropertyAll(
              EdgeInsetsDirectional.only(end: margin),
            ),
            shape: const WidgetStatePropertyAll(RoundedRectangleBorder()),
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
            final size = open ? _openSize : closedFab.size;
            return SizedBox.square(
              dimension: closedFab.size,
              child: Align(
                alignment: AlignmentDirectional.topEnd,
                child: AnimatedContainer(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : kThemeAnimationDuration,
                  curve: Curves.easeInOut,
                  width: size,
                  height: size,
                  child: FloatingActionButton(
                    heroTag: null,
                    shape: open
                        ? _openShape
                        : RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              closedFab.radius,
                            ),
                          ),
                    backgroundColor: open
                        ? colors.primary
                        : colors.primaryContainer,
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
                        : Icon(Icons.add, size: closedFab.iconSize),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
