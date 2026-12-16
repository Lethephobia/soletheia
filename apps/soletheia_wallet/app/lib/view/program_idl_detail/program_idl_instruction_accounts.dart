import 'package:application/program.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../token.dart';
import 'program_idl_definition_link.dart';
import 'program_idl_definition_section.dart';
import 'program_idl_member.dart';
import 'program_idl_member_list.dart';
import 'program_idl_pda_details.dart';

class ProgramIdlInstructionAccounts extends StatelessWidget {
  const ProgramIdlInstructionAccounts({
    super.key,
    required this.accounts,
    required this.pdas,
    required this.accountDefinitions,
    required this.onOpenAccount,
    this.remaining = const [],
  });

  final List<ProgramIdlInstructionAccount> accounts;
  final List<ProgramIdlRemainingAccounts> remaining;
  final Map<String, ProgramIdlPda> pdas;
  final Map<String, CodamaIdlAccount> accountDefinitions;
  final ValueChanged<ProgramIdlEntryId> onOpenAccount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ProgramIdlDefinitionSection(
      title: l10n.programIdlInstructionAccounts,
      child: ProgramIdlMemberList(
        members: [
          ..._members(context, accounts),
          for (final item in remaining)
            ProgramIdlMember(
              name: l10n.programIdlRemainingAccounts,
              docs: item.docs,
              supportingText: _flags(
                context,
                item.isWritable,
                item.isSigner,
                item.isOptional,
              ),
            ),
        ],
      ),
    );
  }

  Iterable<ProgramIdlMember> _members(
    BuildContext context,
    List<ProgramIdlInstructionAccount> items, [
    String prefix = '',
  ]) sync* {
    final l10n = AppLocalizations.of(context);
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
            supportingText: _flags(
              context,
              item.writable,
              item.signer
                  ? ProgramIdlSigner.required
                  : ProgramIdlSigner.notRequired,
              item.optional,
              pdaLabel: item.pda == null ? null : l10n.programIdlPda,
            ),
            details: item.pda == null
                ? null
                : ProgramIdlPdaDetails(definition: item.pda),
          );
        case CodamaIdlInstructionAccount():
          final value = item.defaultValue;
          final pda = value is PdaIdlValue ? value : null;
          final account = accountDefinitions[item.accountLink];
          final target = pda?.name ?? account?.pda;
          final program = pda?.program;
          yield ProgramIdlMember(
            name: name,
            docs: item.docs,
            supportingText: _flags(
              context,
              item.isWritable,
              item.isSigner,
              item.isOptional,
              pdaLabel: switch (target) {
                null => null,
                _ when pda != null => l10n.programIdlDefaultPda,
                _ => l10n.programIdlPda,
              },
            ),
            details: account == null && target == null
                ? null
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (account != null) ...[
                        TokenFieldLabel(l10n.programIdlInstructionAccountType),
                        ProgramIdlDefinitionLink(
                          name: account.name,
                          onOpen: (_) => onOpenAccount(account.id),
                        ),
                        if (target != null) const SizedBox(height: 8),
                      ],
                      if (target != null)
                        ProgramIdlPdaDetails(
                          definition:
                              pda?.definition ??
                              (program == null ? pdas[target] : null),
                          name: program == null ? target : '$program.$target',
                          seeds: pda?.seeds ?? const {},
                          programId: pda?.programId,
                        ),
                    ],
                  ),
          );
      }
    }
  }

  Widget _flags(
    BuildContext context,
    bool writable,
    ProgramIdlSigner signer,
    bool optional, {
    String? pdaLabel,
  }) {
    final l10n = AppLocalizations.of(context);
    return Text(
      [
        ?pdaLabel,
        if (signer == ProgramIdlSigner.required) l10n.programIdlSigner,
        if (signer == ProgramIdlSigner.either) l10n.programIdlEitherSigner,
        writable ? l10n.programIdlWritable : l10n.programIdlReadOnly,
        if (optional) l10n.programIdlOptional,
      ].join(' · '),
    );
  }
}
