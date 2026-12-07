import 'package:application/program.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import 'program_idl_definition_section.dart';
import 'program_idl_member.dart';

class ProgramIdlInstructionAccounts extends StatelessWidget {
  const ProgramIdlInstructionAccounts({
    super.key,
    required this.accounts,
    this.remaining = const [],
  });

  final List<ProgramIdlInstructionAccount> accounts;
  final List<ProgramIdlRemainingAccounts> remaining;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ProgramIdlDefinitionSection(
      title: l10n.programIdlInstructionAccounts,
      children: [
        ..._members(context, accounts),
        for (final item in remaining)
          ProgramIdlMember(
            name: l10n.programIdlRemainingAccounts,
            docs: item.docs,
            value: _flags(
              context,
              item.isWritable,
              item.isSigner,
              item.isOptional,
            ),
          ),
      ],
    );
  }

  Iterable<Widget> _members(
    BuildContext context,
    List<ProgramIdlInstructionAccount> items, [
    String prefix = '',
  ]) sync* {
    for (final item in items) {
      final name = '$prefix${item.name}';
      switch (item) {
        case AnchorIdlInstructionAccounts(:final accounts):
          yield* _members(context, accounts, '$name.');
        case AnchorIdlInstructionAccount():
          yield ProgramIdlMember(
            name: name,
            docs: [
              ...item.docs,
              if (item.address case final address?) address.toBase58(),
            ],
            value: _flags(
              context,
              item.writable,
              item.signer
                  ? ProgramIdlSigner.required
                  : ProgramIdlSigner.notRequired,
              item.optional,
            ),
          );
        case CodamaIdlInstructionAccount():
          yield ProgramIdlMember(
            name: name,
            docs: item.docs,
            value: _flags(
              context,
              item.isWritable,
              item.isSigner,
              item.isOptional,
            ),
          );
      }
    }
  }

  Widget _flags(
    BuildContext context,
    bool writable,
    ProgramIdlSigner signer,
    bool optional,
  ) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Text(
      [
        if (signer == ProgramIdlSigner.required) l10n.programIdlSigner,
        if (signer == ProgramIdlSigner.either) l10n.programIdlEitherSigner,
        writable ? l10n.programIdlWritable : l10n.programIdlReadOnly,
        if (optional) l10n.programIdlOptional,
      ].join(' · '),
      style: theme.textTheme.labelMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
