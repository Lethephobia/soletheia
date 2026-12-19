import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class CopyValueButton extends StatelessWidget {
  const CopyValueButton({
    super.key,
    required this.value,
    required this.copyFailureMessage,
    required this.copyTooltip,
    required this.copiedMessage,
  });

  final String value;
  final String copyFailureMessage;
  final String copyTooltip;
  final String copiedMessage;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.copy),
      tooltip: copyTooltip,
      onPressed: () => _copy(context),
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
