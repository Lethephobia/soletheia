import 'package:material_ui/material_ui.dart';

import 'button_group_action.dart';
import 'button_group_menu.dart';

class TonalSplitButton extends StatelessWidget {
  const TonalSplitButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    required this.menuTooltip,
    required this.menuActions,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final String menuTooltip;
  final List<ButtonGroupAction> menuActions;

  static const _outerCorner = Radius.circular(20);

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : kThemeAnimationDuration;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final colors = Theme.of(context).colorScheme;

    ButtonStyle style({required bool leading, bool open = false}) {
      return FilledButton.styleFrom(
        minimumSize: const Size(48, 40),
        padding: leading
            ? const EdgeInsetsDirectional.fromSTEB(16, 8, 12, 8)
            : EdgeInsets.zero,
        visualDensity: VisualDensity.standard,
        tapTargetSize: MaterialTapTargetSize.padded,
        animationDuration: duration,
        backgroundColor: open
            ? Color.alphaBlend(
                colors.onSecondaryContainer.withValues(alpha: 0.1),
                colors.secondaryContainer,
              )
            : null,
      ).copyWith(
        shape: WidgetStateProperty.resolveWith((states) {
          final inner = switch (states) {
            _ when open => _outerCorner,
            _ when states.contains(WidgetState.pressed) =>
              const Radius.circular(12),
            _
                when states.contains(WidgetState.hovered) ||
                    states.contains(WidgetState.focused) =>
              const Radius.circular(8),
            _ => const Radius.circular(4),
          };
          return RoundedRectangleBorder(
            borderRadius: BorderRadiusDirectional.horizontal(
              start: leading ? _outerCorner : inner,
              end: leading ? inner : _outerCorner,
            ),
          );
        }),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 2,
      children: [
        Flexible(
          child: FilledButton.tonal(
            onPressed: onPressed,
            style: style(leading: true),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                Icon(icon, size: 20),
                Flexible(child: Text(label)),
              ],
            ),
          ),
        ),
        ButtonGroupMenu(
          actions: menuActions,
          builder: (toggle, open) => Semantics(
            expanded: open,
            child: Tooltip(
              message: menuTooltip,
              child: FilledButton.tonal(
                onPressed: toggle,
                style: style(leading: false, open: open),
                child: AnimatedPadding(
                  padding: EdgeInsetsDirectional.only(end: open ? 0 : 2),
                  duration: duration,
                  child: AnimatedRotation(
                    turns: open ? (rtl ? -0.5 : 0.5) : 0,
                    duration: duration,
                    curve: Curves.easeInOut,
                    child: const Icon(Icons.expand_more, size: 22),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
