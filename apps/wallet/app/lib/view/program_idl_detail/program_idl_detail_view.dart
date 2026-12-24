import 'package:application/program.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../program.dart';
import '../../responsive.dart';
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

  static const _padding = EdgeInsets.all(16);
  static const _gap = 24.0;
  final String programId;
  final ProgramIdlEntryRoute route;
  final Widget? leading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(programIdlViewModelProvider(programId));
    final l10n = AppLocalizations.of(context);
    final entry = result.value?.findEntry(
      route.currentCategory,
      route.currentId,
    );
    return ProgramIdlScaffold(
      leading: leading,
      title:
          entry?.name ?? route.types.lastOrNull ?? route.account ?? route.entry,
      subtitle: programIdlCategoryKind(l10n, route.currentCategory),
      body: SingleChildScrollView(
        primary: false,
        padding: _padding,
        child: DetailPaneContent(
          child: SizedBox(
            width: double.infinity,
            child: switch (result) {
              AsyncLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
              AsyncError(value: null) => const SizedBox.shrink(),
              AsyncData(value: null) => Text(l10n.programIdlUnavailable),
              AsyncData(value: final idl?) ||
              AsyncError(value: final idl?) => _content(context, idl, entry),
            },
          ),
        ),
      ),
    );
  }

  Widget _content(
    BuildContext context,
    ProgramIdl idl,
    ProgramIdlEntry? entry,
  ) {
    final l10n = AppLocalizations.of(context);
    if (entry == null) return Text(l10n.programIdlMissing);
    final types = {for (final type in idl.types) type.name: type};
    final names = types.keys.toSet();
    final sections = <Widget>[];

    void docs(List<String> lines) {
      if (lines.isEmpty) return;
      sections.add(
        DetailValueText(
          lines.join('\n'),
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      );
    }

    Widget typeLabel(ProgramIdlType type) {
      return ProgramIdlTypeLabel(
        type: type,
        names: names,
        onOpen: (name) => route.openType(context, types[name]!.id),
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
      section(
        l10n.programIdlDiscriminator,
        DetailValueText(value.bytes.toString()),
      );
    }

    // Modern Anchor stores account and event layouts in same-named types.
    final linked = types[entry.name];
    switch (entry) {
      case IdlInstructionEntry(value: final item):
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
              accountDefinitions: {
                for (final account
                    in idl.accounts.whereType<CodamaIdlAccount>())
                  account.name: account,
              },
              onOpenAccount: (id) => route.openAccount(context, id),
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
      case IdlAccountEntry(value: final AnchorIdlAccountDefinition account):
        docs(account.docs.isEmpty ? linked?.docs ?? [] : account.docs);
        data(account.type ?? linked?.type);
        discriminator(account.discriminator);
      case IdlAccountEntry(value: final CodamaIdlAccount account):
        docs(account.docs);
        if (account.pda case final name?) {
          section(
            l10n.programIdlPda,
            ProgramIdlPdaDetails(
              definition: idl.pdas[name],
              name: name,
            ),
          );
        }
        data(account.data);
      case IdlTypeEntry(value: final type):
        docs(type.docs);
        data(type.type);
      case IdlEventEntry(value: final AnchorIdlEvent event):
        docs(event.docs.isEmpty ? linked?.docs ?? [] : event.docs);
        if (event.fields.isEmpty) {
          data(linked?.type);
        } else {
          fields(l10n.programIdlFields, event.fields);
        }
        discriminator(event.discriminator);
      case IdlEventEntry(value: final CodamaIdlEvent event):
        docs(event.docs);
        data(event.data);
      case IdlErrorEntry(value: final error):
        docs([?error.msg, ...error.docs]);
        section(
          l10n.programIdlErrorCode,
          DetailValueText(error.code.toString()),
        );
    }
    if (sections.isEmpty) return Text(l10n.programIdlNoDetails);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: _gap,
      children: sections,
    );
  }
}
