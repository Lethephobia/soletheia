import 'package:application/program.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../program.dart';
import '../../routing/program_idl_reference.dart';
import 'program_idl_definition_section.dart';
import 'program_idl_instruction_accounts.dart';
import 'program_idl_member.dart';
import 'program_idl_member_list.dart';
import 'program_idl_pda_details.dart';
import 'program_idl_scaffold.dart';
import 'program_idl_type_label.dart';

class ProgramIdlDetailView extends ConsumerWidget {
  const ProgramIdlDetailView({
    super.key,
    required this.programId,
    required this.route,
    this.leading,
  });

  static const _gap = 24.0;
  final String programId;
  final ProgramIdlEntryRoute route;
  final Widget? leading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(programIdlViewModelProvider(programId));
    final l10n = AppLocalizations.of(context);
    final category = route.types.isEmpty
        ? route.category
        : ProgramIdlCategory.types;
    final id = route.types.lastOrNull ?? route.entry;
    final error = category == ProgramIdlCategory.errors
        ? result.value?.errors.where((e) => e.code.toString() == id).firstOrNull
        : null;
    return ProgramIdlScaffold(
      leading: leading,
      title: error?.name ?? id,
      subtitle: category.kind(l10n),
      body: switch (result) {
        AsyncLoading() => const Center(child: CircularProgressIndicator()),
        AsyncError(value: null) => const SizedBox.shrink(),
        AsyncData(value: null) => Text(l10n.programIdlUnavailable),
        AsyncData(value: final idl?) || AsyncError(value: final idl?) =>
          _content(context, idl, category, id, error),
      },
    );
  }

  Widget _content(
    BuildContext context,
    ProgramIdl idl,
    ProgramIdlCategory category,
    String id,
    ProgramIdlErrorCode? error,
  ) {
    final l10n = AppLocalizations.of(context);
    final types = {for (final type in idl.types) type.name: type};
    final names = types.keys.toSet();
    final sections = <Widget>[];

    void docs(List<String> lines) {
      if (lines.isEmpty) return;
      sections.add(
        Text(lines.join('\n'), style: Theme.of(context).textTheme.bodyLarge),
      );
    }

    Widget typeLabel(ProgramIdlType type) {
      return ProgramIdlTypeLabel(
        type: type,
        names: names,
        onOpen: (name) => route.openType(context, name),
      );
    }

    void section(String title, Widget child) {
      sections.add(ProgramIdlDefinitionSection(title: title, child: child));
    }

    void members(String title, List<ProgramIdlMember> items) {
      if (items.isEmpty) return;
      section(title, ProgramIdlMemberList(members: items));
    }

    void fields(String title, List<ProgramIdlField> items) {
      members(title, [
        for (final field in items)
          ProgramIdlMember(
            name: field.name,
            docs: field.docs,
            supportingText: typeLabel(field.type),
          ),
      ]);
    }

    void data(ProgramIdlType? type) {
      switch (type) {
        case StructIdlType(fields: final items) when items.isNotEmpty:
          fields(l10n.programIdlFields, items);
        case EnumIdlType(:final variants):
          members(l10n.programIdlVariants, [
            for (final variant in variants)
              ProgramIdlMember(
                name: variant.name,
                docs: variant.docs,
                supportingText: variant.type == null
                    ? null
                    : typeLabel(variant.type!),
              ),
          ]);
        case null:
          break;
        default:
          section(l10n.programIdlType, typeLabel(type));
      }
    }

    void discriminator(ProgramIdlDiscriminator? value) {
      if (value == null) return;
      section(l10n.programIdlDiscriminator, Text(value.bytes.toString()));
    }

    // Modern Anchor stores account and event layouts in same-named types.
    final linked = types[id];
    final missing = Text(l10n.programIdlMissing);
    switch (category) {
      case ProgramIdlCategory.instructions:
        final item = idl.allInstructions
            .where((entry) => entry.name == id)
            .firstOrNull;
        if (item == null) return missing;
        docs(item.docs);
        final remaining = item is CodamaIdlInstruction
            ? item.remainingAccounts
            : const <ProgramIdlRemainingAccounts>[];
        fields(l10n.programIdlArguments, switch (item) {
          AnchorIdlInstruction(:final args) => args,
          CodamaIdlInstruction(:final arguments) => arguments,
        });
        if (item is CodamaIdlInstruction) {
          fields(l10n.programIdlExtraArguments, item.extraArguments);
        }
        if (item.accounts.isNotEmpty || remaining.isNotEmpty) {
          sections.add(
            ProgramIdlInstructionAccounts(
              accounts: item.accounts,
              pdas: idl.pdas,
              accountPdas: {
                for (final account in idl.accounts)
                  if (account case CodamaIdlAccount(:final pda?))
                    account.name: pda,
              },
              remaining: remaining,
            ),
          );
        }
        switch (item) {
          case AnchorIdlInstruction(:final returns):
            if (returns != null) {
              section(l10n.programIdlReturns, typeLabel(returns));
            }
            discriminator(item.discriminator);
          case CodamaIdlInstruction(:final subInstructions):
            members(l10n.programIdlSubInstructions, [
              for (final child in subInstructions)
                ProgramIdlMember(name: child.name, docs: child.docs),
            ]);
        }
      case ProgramIdlCategory.accounts:
        final item = idl.accounts
            .where((entry) => entry.name == id)
            .firstOrNull;
        switch (item) {
          case null:
            return missing;
          case AnchorIdlAccountDefinition():
            docs(item.docs.isEmpty ? linked?.docs ?? [] : item.docs);
            data(item.type ?? linked?.type);
            discriminator(item.discriminator);
          case CodamaIdlAccount():
            docs(item.docs);
            if (item.pda case final name?) {
              section(
                l10n.programIdlPda,
                ProgramIdlPdaDetails(
                  definition: idl.pdas[name],
                  name: name,
                ),
              );
            }
            data(item.data);
        }
      case ProgramIdlCategory.types:
        if (linked == null) return missing;
        docs(linked.docs);
        data(linked.type);
      case ProgramIdlCategory.events:
        final item = idl.events.where((entry) => entry.name == id).firstOrNull;
        switch (item) {
          case null:
            return missing;
          case AnchorIdlEvent():
            docs(item.docs.isEmpty ? linked?.docs ?? [] : item.docs);
            if (item.fields.isEmpty) {
              data(linked?.type);
            } else {
              fields(l10n.programIdlFields, item.fields);
            }
            discriminator(item.discriminator);
          case CodamaIdlEvent():
            docs(item.docs);
            data(item.data);
        }
      case ProgramIdlCategory.errors:
        if (error == null) return missing;
        docs([?error.msg, ...error.docs]);
        section(l10n.programIdlErrorCode, Text(error.code.toString()));
    }
    if (sections.isEmpty) return Text(l10n.programIdlNoDetails);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: _gap,
      children: sections,
    );
  }
}
