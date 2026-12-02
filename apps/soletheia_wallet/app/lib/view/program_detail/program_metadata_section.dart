import 'package:application/program.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../token.dart';
import 'program_detail_view_model.dart';
import 'program_read_failure.dart';

class ProgramMetadataSection extends ConsumerWidget {
  const ProgramMetadataSection({super.key, required this.programId});

  final String programId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = programDetailViewModelProvider(programId);
    final state = ref.watch(provider.select((state) => state.metadata));
    return TokenDetailSection(
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.programDetailMetadata,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        switch (state) {
          AsyncLoading() => const LinearProgressIndicator(),
          AsyncError() => ProgramReadFailure(
            message: l10n.programDetailMetadataFailure,
            onRetry: ref.read(provider.notifier).retryMetadata,
          ),
          AsyncData(value: null) => Text(l10n.programDetailMetadataUnavailable),
          AsyncData(:final value?) => _fields(l10n, value),
        },
      ],
    );
  }

  Widget _fields(AppLocalizations l10n, ProgramMetadata metadata) {
    return TokenDetailSection(
      children: [
        if (metadata.description case final description?)
          Text(description.value),
        TokenDetailAddressField(
          label: l10n.programDetailMetadataAddress,
          address: metadata.address,
          copyTooltip: l10n.programDetailCopyMetadataAddress,
          copiedMessage: l10n.accountAddressCopied,
        ),
        TokenAuthorityField(
          label: l10n.programDetailMetadataAuthority,
          authority: metadata.authority,
          copyTooltip: l10n.programDetailCopyMetadataAuthority,
          copiedMessage: l10n.accountAddressCopied,
        ),
        TokenDetailField(
          label: l10n.programDetailMetadataMutable,
          value: Text(
            metadata.mutable ? l10n.programDetailYes : l10n.programDetailNo,
          ),
        ),
        for (final (label, uri) in [
          (l10n.programDetailProjectUrl, metadata.projectUrl),
          (l10n.programDetailSourceCode, metadata.sourceCode),
          (l10n.programDetailSdk, metadata.sdk),
          (l10n.programDetailSecurityPolicy, metadata.policy),
        ])
          if (uri != null)
            TokenDetailField(label: label, value: MetadataUriLink(uri.value)),
        for (final (label, value) in [
          (l10n.programDetailVersion, metadata.version),
          (l10n.programDetailNotification, metadata.notification),
          (l10n.programDetailSourceRelease, metadata.sourceRelease),
          (l10n.programDetailSourceRevision, metadata.sourceRevision),
          (l10n.programDetailContacts, metadata.contacts.join('\n')),
          (l10n.programDetailLanguages, metadata.preferredLanguages.join(', ')),
          (l10n.programDetailEncryption, metadata.encryption),
          (l10n.programDetailAuditors, metadata.auditors.join('\n')),
          (l10n.programDetailAcknowledgements, metadata.acknowledgements),
          (l10n.programDetailExpiry, metadata.expiry),
        ])
          if (value != null && value.isNotEmpty)
            TokenDetailField(label: label, value: Text(value)),
      ],
    );
  }
}
