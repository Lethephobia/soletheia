import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'button_group_action.dart';
import 'button_group_menu.dart';

/// A single row of tonal actions that share space with the pressed button.
class StandardButtonGroup extends StatefulWidget {
  const StandardButtonGroup({super.key, required this.actions});

  final List<ButtonGroupAction> actions;

  @override
  State<StandardButtonGroup> createState() => _StandardButtonGroupState();
}

class _StandardButtonGroupState extends State<StandardButtonGroup> {
  static const _spacing = 12.0;
  static const _iconSize = 18.0;
  static const _labelGap = 8.0;
  static const _horizontalPadding = 16.0;
  static const _overflowWidth = 56.0;
  static const _neighborShift = 6.0;

  // The trailing controller belongs to the overflow action.
  final _states = <WidgetStatesController>[];

  @override
  void initState() {
    super.initState();
    _syncControllers();
  }

  @override
  void didUpdateWidget(StandardButtonGroup oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncControllers();
  }

  void _syncControllers() {
    final count = widget.actions.length + 1;
    while (_states.length < count) {
      _states.add(WidgetStatesController());
    }
    while (_states.length > count) {
      _states.removeLast().dispose();
    }
    // Update disabled states before descendants start rebuilding the buttons.
    for (final (index, action) in widget.actions.indexed) {
      _states[index].update(WidgetState.disabled, action.onPressed == null);
    }
    _states.last.update(WidgetState.disabled, false);
  }

  @override
  void dispose() {
    for (final controller in _states) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final actions = widget.actions;
    final textStyle = Theme.of(context).textTheme.labelLarge!;
    final measure = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.localeOf(context),
    );
    final widths = <double>[];
    for (final action in actions) {
      measure.text = TextSpan(
        text: action.label,
        style: MediaQuery.boldTextOf(context)
            ? textStyle.merge(const TextStyle(fontWeight: FontWeight.bold))
            : textStyle,
      );
      measure.layout();
      widths.add(
        measure.width.ceilToDouble() +
            _iconSize +
            _labelGap +
            2 * _horizontalPadding,
      );
    }
    measure.dispose();

    final more = MaterialLocalizations.of(context).moreButtonTooltip;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : kThemeAnimationDuration;
    return LayoutBuilder(
      builder: (context, constraints) {
        var visible = actions.length;
        var total =
            widths.fold(0.0, (sum, width) => sum + width) +
            _spacing * math.max(0, visible - 1);
        if (total > constraints.maxWidth) {
          total += _overflowWidth + _spacing;
          while (visible > 0 && total > constraints.maxWidth) {
            total -= widths[--visible] + _spacing;
          }
        }
        final hidden = actions.sublist(visible);
        final shown = [
          for (var i = 0; i < visible; i++) i,
          if (hidden.isNotEmpty) actions.length,
        ];
        return ListenableBuilder(
          listenable: Listenable.merge(List.of(_states)),
          builder: (context, _) {
            final pressed = shown.indexWhere(
              (index) => _states[index].value.contains(WidgetState.pressed),
            );
            final children = <Widget>[];
            for (final (position, index) in shown.indexed) {
              final overflow = index == actions.length;
              final active = position == pressed;
              var delta = 0.0;
              if (active) {
                if (position > 0) delta += _neighborShift;
                if (position < shown.length - 1) delta += _neighborShift;
              } else if (pressed >= 0 && (position - pressed).abs() == 1) {
                delta = -_neighborShift;
              }
              final style = FilledButton.styleFrom(
                textStyle: textStyle,
                padding: const EdgeInsets.symmetric(vertical: 8),
                minimumSize: const Size(48, 40),
                tapTargetSize: MaterialTapTargetSize.padded,
                visualDensity: VisualDensity.standard,
                animationDuration: duration,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(active ? 8 : 24),
                ),
              );
              Widget button;
              if (overflow) {
                button = ButtonGroupMenu(
                  actions: hidden,
                  builder: (toggle, _) => Tooltip(
                    message: more,
                    child: FilledButton.tonal(
                      statesController: _states[index],
                      style: style,
                      onPressed: toggle,
                      child: const Icon(Icons.more_horiz),
                    ),
                  ),
                );
              } else {
                final action = actions[index];
                button = FilledButton.tonal(
                  style: style,
                  statesController: _states[index],
                  onPressed: action.onPressed,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: _labelGap,
                    children: [
                      Icon(action.icon, size: _iconSize),
                      Text(action.label),
                    ],
                  ),
                );
              }
              final width = overflow ? _overflowWidth : widths[index];
              children.add(
                TweenAnimationBuilder<double>(
                  key: ValueKey(overflow ? more : actions[index].label),
                  tween: Tween(begin: 0, end: delta),
                  duration: duration,
                  curve: Curves.easeOut,
                  builder: (_, shift, child) {
                    return SizedBox(
                      width: math.min(constraints.maxWidth, width + shift),
                      child: child,
                    );
                  },
                  child: button,
                ),
              );
            }
            return Align(
              alignment: AlignmentDirectional.centerStart,
              child: Shortcuts(
                shortcuts: const {
                  SingleActivator(LogicalKeyboardKey.arrowLeft):
                      DirectionalFocusIntent(TraversalDirection.left),
                  SingleActivator(LogicalKeyboardKey.arrowRight):
                      DirectionalFocusIntent(TraversalDirection.right),
                },
                child: FocusTraversalGroup(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: _spacing,
                    children: children,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
