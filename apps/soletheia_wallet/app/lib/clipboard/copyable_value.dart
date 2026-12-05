import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class CopyableValue extends StatelessWidget {
  const CopyableValue({
    super.key,
    required this.value,
    required this.color,
    required this.copyFailureMessage,
    required this.copyTooltip,
    required this.copiedMessage,
  });

  static const _radius = BorderRadius.all(Radius.circular(16));
  static const _padding = EdgeInsetsDirectional.fromSTEB(16, 4, 4, 4);
  static const _spacing = 4.0;

  final String value;
  final Color color;
  final String copyFailureMessage;
  final String copyTooltip;
  final String copiedMessage;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: _radius,
      textStyle: DefaultTextStyle.of(context).style,
      child: Padding(
        padding: _padding,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: _spacing,
          children: [
            Flexible(child: Text(value)),
            IconButton(
              icon: const Icon(Icons.copy),
              tooltip: copyTooltip,
              onPressed: () => _copy(context),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _copy(BuildContext context) async {
    var message = copiedMessage;
    try {
      await Clipboard.setData(ClipboardData(text: value));
    } on PlatformException {
      message = copyFailureMessage;
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }
}
