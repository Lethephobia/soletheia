import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';

class TransactionOptionalValueField extends StatefulWidget {
  const TransactionOptionalValueField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.helperText,
    this.errorText,
  });

  final String label;
  final String value;
  final ValueChanged<String> onChanged;
  final String? helperText;
  final String? errorText;

  @override
  State<TransactionOptionalValueField> createState() {
    return _TransactionOptionalValueFieldState();
  }
}

class _TransactionOptionalValueFieldState
    extends State<TransactionOptionalValueField> {
  late final _controller = TextEditingController(text: widget.value);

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
      keyboardType: TextInputType.number,
      onChanged: widget.onChanged,
      decoration: InputDecoration(
        labelText: widget.label,
        helperText: widget.helperText,
        helperMaxLines: 3,
        errorText: widget.errorText,
        errorMaxLines: 4,
        suffixIcon: widget.value.isEmpty
            ? null
            : IconButton(
                tooltip: l10n.transactionConfigEditClear,
                onPressed: () {
                  _controller.clear();
                  widget.onChanged('');
                },
                icon: const Icon(Icons.clear),
              ),
      ),
    );
  }
}
