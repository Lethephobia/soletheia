import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../program.dart';
import '../../token.dart';
import 'program_idl_scaffold.dart';

class ProgramIdlOverviewView extends ConsumerWidget {
  const ProgramIdlOverviewView({super.key, required this.programId});

  final String programId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final result = ref.watch(programIdlViewModelProvider(programId));
    return ProgramIdlScaffold(
      title: l10n.programIdlOverview,
      body: switch (result) {
        AsyncLoading() ||
        AsyncError(value: null) ||
        AsyncData(value: null) => const SizedBox.shrink(),
        AsyncData(value: final idl?) ||
        AsyncError(value: final idl?) => TokenDetailSection(
          children: [
            if (idl.version case final version?)
              TokenDetailField(
                label: l10n.programIdlVersion,
                value: Text(version),
              ),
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
      },
    );
  }
}
