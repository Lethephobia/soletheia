import 'package:material_ui/material_ui.dart';

import '../../button_group.dart';
import '../../l10n.dart';
import 'transaction_limit_mode.dart';

class TransactionLimitField extends StatelessWidget {
  const TransactionLimitField({
    super.key,
    required this.mode,
    required this.onModeChanged,
    required this.valueLabel,
    required this.value,
    required this.onChanged,
    required this.maximum,
    required this.invalid,
  });

  final TransactionLimitMode mode;
  final ValueChanged<TransactionLimitMode> onModeChanged;
  final String valueLabel;
  final String value;
  final ValueChanged<String> onChanged;
  final String maximum;
  final bool invalid;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        ConnectedButtonGroup(
          label: l10n.transactionConfigEditMode,
          options: TransactionLimitMode.values,
          value: mode,
          labelFor: (option) {
            return switch (option) {
              TransactionLimitMode.auto => l10n.transactionConfigEditAuto,
              TransactionLimitMode.fixed => l10n.transactionConfigEditFixed,
            };
          },
          onChanged: onModeChanged,
        ),
        if (mode == TransactionLimitMode.auto)
          Text(
            l10n.transactionConfigEditAutoHint,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          )
        else
          TextFormField(
            initialValue: value,
            onChanged: onChanged,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: valueLabel,
              helperText: l10n.transactionConfigEditLimitHint(maximum),
              helperMaxLines: 2,
              errorText: invalid
                  ? l10n.transactionConfigEditInvalidLimit(maximum)
                  : null,
              errorMaxLines: 3,
            ),
          ),
      ],
    );
  }
}
