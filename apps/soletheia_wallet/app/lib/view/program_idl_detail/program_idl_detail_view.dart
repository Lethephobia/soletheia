import 'package:application/program.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../program.dart';
import '../../responsive.dart';
import '../../token.dart';
import 'program_idl_error_list.dart';
import 'program_idl_json_section.dart';
import 'program_idl_name_list.dart';
import 'program_idl_section.dart';

class ProgramIdlDetailView extends ConsumerWidget {
  const ProgramIdlDetailView({super.key, required this.programId});

  static const _padding = EdgeInsets.all(16);
  final String programId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final result = ref.watch(programIdlViewModelProvider(programId));
    return TokenDetailScaffold(
      address: 'idl/$programId',
      title: l10n.programIdlTitle,
      // Share a selection across lazily built JSON lines.
      isBodySelectable: result.value != null,
      progress: result.hasError
          ? LinearProgressIndicator(semanticsLabel: l10n.programIdlRetrying)
          : null,
      body: switch (result) {
        AsyncLoading() => const SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator()),
        ),
        AsyncError(value: null) => const SliverToBoxAdapter(),
        AsyncData(value: null) => SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: Text(l10n.programIdlUnavailable)),
        ),
        AsyncData(value: final idl?) ||
        AsyncError(value: final idl?) => _content(context, idl),
      },
    );
  }

  Widget _content(BuildContext context, ProgramIdl idl) {
    return SliverPadding(
      padding: DetailPane.contentPaddingOf(context, _padding),
      sliver: SliverMainAxisGroup(
        slivers: [
          SelectionContainer.disabled(child: _definitions(context, idl)),
          ProgramIdlJsonSection(document: idl.json),
        ],
      ),
    );
  }

  Widget _definitions(BuildContext context, ProgramIdl idl) {
    final l10n = AppLocalizations.of(context);
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: TokenDetailSection(
            children: [
              TokenDetailField(
                label: l10n.programIdlSource,
                value: Text(programIdlSourceLabel(l10n, idl.source)),
              ),
              TokenDetailAddressField(
                label: l10n.programIdlAccountAddress,
                address: idl.address,
                copyTooltip: l10n.programIdlCopyAccountAddress,
                copiedMessage: l10n.programIdlAccountAddressCopied,
              ),
              if (idl.authority case final authority?)
                TokenDetailAddressField(
                  label: l10n.programIdlAuthorityAddress,
                  address: authority,
                  copyTooltip: l10n.programIdlCopyAuthorityAddress,
                  copiedMessage: l10n.programIdlAuthorityAddressCopied,
                )
              else
                TokenDetailField(
                  label: l10n.programIdlAuthorityAddress,
                  value: Text(l10n.programIdlNoAuthority),
                ),
            ],
          ),
        ),
        for (final (title, names) in [
          (
            l10n.programIdlInstructions,
            idl.instructions.map((entry) => entry.name),
          ),
          (
            l10n.programIdlAccounts,
            idl.accounts.map((entry) => entry.name),
          ),
          (l10n.programIdlTypes, idl.types.map((entry) => entry.name)),
          (
            l10n.programIdlEvents,
            idl.events.map((entry) => entry.name),
          ),
        ])
          if (names.isNotEmpty)
            ProgramIdlSection(
              key: ValueKey(title),
              title: title,
              action: Text(names.length.toString()),
              sliver: ProgramIdlNameList(names: names.toList()),
            ),
        if (idl.errors.isNotEmpty)
          ProgramIdlSection(
            key: ValueKey(l10n.programIdlErrors),
            title: l10n.programIdlErrors,
            action: Text(idl.errors.length.toString()),
            sliver: ProgramIdlErrorList(errors: idl.errors),
          ),
      ],
    );
  }
}
