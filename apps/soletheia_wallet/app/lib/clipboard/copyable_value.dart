import 'package:material_ui/material_ui.dart';

import 'copy_value_button.dart';

class CopyableValue extends StatelessWidget {
  const CopyableValue({
    super.key,
    required this.value,
    required this.copyFailureMessage,
    required this.copyTooltip,
    required this.copiedMessage,
  });

  static const _radius = BorderRadius.all(Radius.circular(16));
  static const _padding = EdgeInsetsDirectional.fromSTEB(16, 4, 4, 4);
  static const _spacing = 4.0;

  final String value;
  final String copyFailureMessage;
  final String copyTooltip;
  final String copiedMessage;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      borderRadius: _radius,
      textStyle: DefaultTextStyle.of(context).style,
      child: Padding(
        padding: _padding,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: _spacing,
          children: [
            Flexible(child: Text(value)),
            CopyValueButton(
              value: value,
              copyFailureMessage: copyFailureMessage,
              copyTooltip: copyTooltip,
              copiedMessage: copiedMessage,
            ),
          ],
        ),
      ),
    );
  }
}
