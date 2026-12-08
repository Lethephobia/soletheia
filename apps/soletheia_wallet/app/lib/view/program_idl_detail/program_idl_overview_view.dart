import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../account.dart';
import '../../l10n.dart';
import '../../program.dart';
import '../../responsive.dart';
import '../../routing/program_idl_reference.dart';
import '../../token.dart';
import '../program_detail/program_detail_title.dart';
import '../program_detail/program_detail_view_model.dart';
import '../program_detail/program_metadata_section.dart';

class ProgramIdlOverviewView extends ConsumerWidget {
  const ProgramIdlOverviewView({super.key, required this.programId});

  static const _padding = EdgeInsets.all(16);
  final String programId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(programDetailViewModelProvider(programId));
    final name = state.referenceProgramName;
    final metadata = state.metadata.value;
    return TokenDetailScaffold(
      address: programId,
      title: l10n.programIdlOverview,
      flexibleTitle: name == null
          ? null
          : ProgramDetailTitle(name: name, logo: state.displayInfo.logo),
      actions: [
        IconButton(
          tooltip: l10n.programIdlViewJson,
          onPressed: () => ProgramIdlJsonRoute.open(context),
          icon: const Icon(Icons.data_object),
        ),
      ],
      body: SliverPadding(
        padding: DetailPane.contentPaddingOf(context, _padding),
        sliver: SliverToBoxAdapter(
          child: switch (state.idl) {
            AsyncLoading() ||
            AsyncError(value: null) ||
            AsyncData(value: null) => const SizedBox.shrink(),
            AsyncData(value: final idl?) ||
            AsyncError(value: final idl?) => TokenDetailSection(
              children: [
                if (state.displayInfo.description case final description?)
                  Text(description.value),
                TokenDetailField(
                  label: l10n.programIdlProgramId,
                  value: CopyableAddress(
                    address: programId,
                    copyTooltip: l10n.programCopyId,
                    copiedMessage: l10n.programIdCopied,
                  ),
                ),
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
                if (state.metadata.hasError)
                  LinearProgressIndicator(
                    semanticsLabel: l10n.programMetadataRetrying,
                  ),
                if (metadata != null)
                  ...ProgramMetadataSection.documentFields(
                    context,
                    metadata,
                    programVersion: idl.version,
                  ),
              ],
            ),
          },
        ),
      ),
    );
  }
}
