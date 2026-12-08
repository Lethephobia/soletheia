import 'dart:convert';

import 'package:application/transaction.dart';
import 'package:material_ui/material_ui.dart';

import '../../program/program_idl_type_formatter.dart';
import '../../responsive.dart';

class TransactionInstructionArgumentTile extends StatelessWidget {
  const TransactionInstructionArgumentTile({
    super.key,
    required this.argument,
    required this.isFirst,
    required this.isLast,
  });

  static const _json = JsonEncoder.withIndent('  ');
  static const _outerCorner = Radius.circular(16);
  static const _valuePadding = EdgeInsetsDirectional.fromSTEB(16, 0, 24, 12);

  final DecodedInstructionArgument argument;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final value = argument.value;
    final (text, structured) = switch (value) {
      ArrayInstructionValue() ||
      StructInstructionValue() => (_json.convert(value.toJsonValue()), true),
      StringInstructionValue(value: '') => ('""', false),
      _ => (value.toJsonValue().toString(), false),
    };
    final style = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurface,
      fontFamily: 'Menlo',
      fontFamilyFallback: const ['monospace'],
    );
    final content = Text(text, style: style);
    return Material(
      color: theme.colorScheme.surfaceContainerLowest,
      borderRadius: BorderRadius.vertical(
        top: isFirst ? _outerCorner : Radius.zero,
        bottom: isLast ? _outerCorner : Radius.zero,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            title: Text(argument.name),
            subtitle: Text(
              ProgramIdlTypeFormatter.format(argument.type),
              style: style?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
          Padding(
            padding: _valuePadding,
            child: structured ? DetailSelectionArea(child: content) : content,
          ),
        ],
      ),
    );
  }
}
