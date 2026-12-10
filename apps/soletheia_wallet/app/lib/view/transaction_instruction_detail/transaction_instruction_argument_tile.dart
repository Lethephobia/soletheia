import 'dart:convert';

import 'package:application/transaction.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../program/program_idl_type_formatter.dart';
import '../../responsive.dart';

class TransactionInstructionArgumentTile extends StatelessWidget {
  const TransactionInstructionArgumentTile({
    super.key,
    required this.argument,
    required this.isFirst,
    required this.isLast,
  });

  static const _outerCorner = Radius.circular(16);

  final DecodedInstructionArgument argument;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final value = argument.value;
    final (text, structured) = switch (value) {
      IntegerInstructionValue() || FloatingPointInstructionValue() => (
        formatDecimal(
          value.toJsonValue().toString(),
          AppLocalizations.of(context).localeName,
        ),
        false,
      ),
      ArrayInstructionValue() ||
      StructInstructionValue() => (jsonEncode(value.toJsonValue()), true),
      StringInstructionValue(:final value)
          when value.isEmpty || value.contains('\n') || value.contains('\r') =>
        (jsonEncode(value), false),
      _ => (value.toJsonValue().toString(), false),
    };
    final style = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurface,
      fontFamily: 'Menlo',
      fontFamilyFallback: const ['monospace'],
    );
    final content = Text(
      text.replaceAll('\u2028', r'\u2028').replaceAll('\u2029', r'\u2029'),
      style: style,
      textAlign: structured ? TextAlign.start : TextAlign.end,
    );
    return Material(
      color: theme.colorScheme.surfaceContainerLowest,
      borderRadius: BorderRadius.vertical(
        top: isFirst ? _outerCorner : Radius.zero,
        bottom: isLast ? _outerCorner : Radius.zero,
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 24, 0),
        child: Row(
          spacing: 16,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              flex: 2,
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(argument.name),
                subtitle: Text(
                  ProgramIdlTypeFormatter.format(argument.type),
                  style: style?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            Flexible(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: structured
                    ? DetailSelectionArea(child: content)
                    : content,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
