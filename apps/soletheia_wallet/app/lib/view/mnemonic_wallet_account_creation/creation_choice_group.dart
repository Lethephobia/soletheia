import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Single-select connected buttons used by the two account creation controls.
class CreationChoiceGroup<T extends Enum> extends StatelessWidget {
  const CreationChoiceGroup({
    super.key,
    required this.label,
    required this.options,
    required this.labelFor,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final List<T> options;
  final String Function(T) labelFor;
  final T value;
  final ValueChanged<T>? onChanged;

  static const _spacing = 2.0;
  static const _headingSpacing = 4.0;
  static const _innerRadius = Radius.circular(8);
  static const _outerRadius = Radius.circular(28);
  static const _checkSize = 16.0;
  static const _labelGap = 2.0;
  static const _padding = 4.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelLarge!;
    final colors = theme.colorScheme;
    final measurer = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    );
    final widths = <int>[];
    for (final option in options) {
      measurer.text = TextSpan(text: labelFor(option), style: style);
      measurer.layout();
      widths.add(
        math
            .max(
              kMinInteractiveDimension,
              measurer.width + _checkSize + _labelGap + 2 * _padding,
            )
            .ceil(),
      );
    }
    measurer.dispose();
    final buttonsLayout = LayoutBuilder(
      builder: (context, constraints) {
        final vertical =
            widths.fold(0, (a, b) => a + b) + _spacing * (options.length - 1) >
            constraints.maxWidth;
        final buttons = <Widget>[];
        for (var index = 0; index < options.length; index++) {
          final option = options[index];
          final selected = value == option;
          final start = index == 0 ? _outerRadius : _innerRadius;
          final end = index == options.length - 1 ? _outerRadius : _innerRadius;
          final BorderRadiusGeometry corners = selected
              ? const BorderRadius.all(_outerRadius)
              : vertical
              ? BorderRadius.vertical(top: start, bottom: end)
              : BorderRadiusDirectional.horizontal(start: start, end: end);
          final button = Semantics(
            checked: selected,
            inMutuallyExclusiveGroup: true,
            child: FilledButton.tonal(
              style: FilledButton.styleFrom(
                minimumSize: const Size(
                  kMinInteractiveDimension,
                  kMinInteractiveDimension,
                ),
                padding: const EdgeInsets.symmetric(horizontal: _padding),
                backgroundColor: selected
                    ? colors.primary
                    : colors.secondaryContainer,
                foregroundColor: selected
                    ? colors.onPrimary
                    : colors.onSecondaryContainer,
                shape: RoundedRectangleBorder(borderRadius: corners),
              ),
              onPressed: onChanged == null ? null : () => onChanged!(option),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: _labelGap,
                children: [
                  if (selected) const Icon(Icons.check, size: _checkSize),
                  Text(labelFor(option)),
                ],
              ),
            ),
          );
          buttons.add(
            vertical ? button : Expanded(flex: widths[index], child: button),
          );
        }
        if (vertical) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: _spacing,
            children: buttons,
          );
        }
        return Row(spacing: _spacing, children: buttons);
      },
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: _headingSpacing,
        children: [
          ExcludeSemantics(
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: onChanged == null
                    ? theme.disabledColor
                    : colors.onSurfaceVariant,
              ),
            ),
          ),
          buttonsLayout,
        ],
      ),
    );
  }
}
