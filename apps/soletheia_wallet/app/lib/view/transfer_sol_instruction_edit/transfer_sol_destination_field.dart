import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import 'transfer_sol_destination_error.dart';

class TransferSolDestinationField extends StatefulWidget {
  const TransferSolDestinationField({
    super.key,
    required this.value,
    required this.error,
    required this.onChanged,
    required this.onScan,
  });

  final String value;
  final TransferSolDestinationError? error;
  final ValueChanged<String> onChanged;
  final VoidCallback onScan;

  @override
  State<TransferSolDestinationField> createState() {
    return _TransferSolDestinationFieldState();
  }
}

class _TransferSolDestinationFieldState
    extends State<TransferSolDestinationField> {
  late final _controller = TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(TransferSolDestinationField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controller.text != widget.value) {
      _controller.text = widget.value;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextFormField(
      controller: _controller,
      onChanged: widget.onChanged,
      autocorrect: false,
      enableSuggestions: false,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: l10n.transferSolInstructionDestination,
        suffixIcon: IconButton(
          tooltip: l10n.transferSolInstructionScanDestination,
          icon: const Icon(Icons.qr_code_scanner),
          onPressed: widget.onScan,
        ),
        helperText: l10n.transferSolInstructionRequired,
        errorMaxLines: 3,
        errorText: switch (widget.error) {
          TransferSolDestinationError.invalidAddress =>
            l10n.transferSolInstructionInvalidDestination,
          TransferSolDestinationError.sameAsSource =>
            l10n.transferSolInstructionMaxToSelf,
          null => null,
        },
      ),
    );
  }
}
