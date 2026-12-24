import 'dart:convert';

import 'package:application/transaction.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../program/program_idl_type_formatter.dart';
import '../../responsive.dart';
import 'transaction_instruction_field_label.dart';

class TransactionInstructionArgumentField extends StatelessWidget {
  const TransactionInstructionArgumentField({
    super.key,
    required this.argument,
  });

  static const _radius = BorderRadius.all(Radius.circular(16));
  static const _padding = EdgeInsets.symmetric(horizontal: 16, vertical: 12);

  final DecodedInstructionArgument argument;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final value = argument.value;
    final (text, enclosed) = switch (value) {
      IntegerInstructionValue() || FloatingPointInstructionValue() => (
        formatDecimal(
          value.toJsonValue().toString(),
          AppLocalizations.of(context).localeName,
        ),
        false,
      ),
      PublicKeyInstructionValue(:final value) => (value.toBase58(), true),
      ArrayInstructionValue() ||
      StructInstructionValue() => (jsonEncode(value.toJsonValue()), true),
      StringInstructionValue(:final value)
          when value.isEmpty || value.contains('\n') || value.contains('\r') =>
        (jsonEncode(value), false),
      StringInstructionValue() ||
      BooleanInstructionValue() ||
      AbsentInstructionValue() => (value.toJsonValue().toString(), false),
    };
    final style = enclosed
        ? theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface,
            fontFamily: 'Menlo',
            fontFamilyFallback: const ['monospace'],
          )
        : theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurface,
          );
    final content = Text(
      text.replaceAll('\u2028', r'\u2028').replaceAll('\u2029', r'\u2029'),
      style: style,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TransactionInstructionFieldLabel(
          name: argument.name,
          type: ProgramIdlTypeFormatter.format(argument.type),
          docs: argument.docs,
        ),
        if (enclosed)
          Material(
            color: theme.colorScheme.surfaceContainerLowest,
            borderRadius: _radius,
            child: Padding(
              padding: _padding,
              child: DetailSelectionArea(child: content),
            ),
          )
        else
          content,
      ],
    );
  }
}
