import 'package:application/program.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../account.dart';
import '../../l10n.dart';
import '../../program.dart';
import '../../responsive.dart';
import '../../token.dart';
import 'program_detail_view_model.dart';

class ProgramMetadataSection extends ConsumerWidget {
  const ProgramMetadataSection({super.key, required this.programId});

  static const _padding = EdgeInsets.only(top: 24);

  final String programId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = programDetailViewModelProvider(programId);
    final state = ref.watch(provider.select((state) => state.metadata));
    final description = ref.watch(
      provider.select((state) => state.displayInfo.description),
    );
    final content = switch (state) {
      AsyncLoading() => null,
      AsyncData(value: null) =>
        description == null ? null : DetailValueText(description.value),
      AsyncError(:final value) => TokenDetailSection(
        children: [
          DetailProgressIndicator(
            semanticsLabel: AppLocalizations.of(context)
                .programMetadataRetrying,
          ),
          if (value != null)
            _fields(context, value, description)
          else if (description != null)
            DetailValueText(description.value),
        ],
      ),
      AsyncData(:final value?) => _fields(context, value, description),
    };
    if (content == null) return const SizedBox.shrink();
    return Padding(padding: _padding, child: content);
  }

  Widget _fields(
    BuildContext context,
    ProgramMetadata metadata,
    ProgramDescription? description,
  ) {
    final l10n = AppLocalizations.of(context);
    return TokenDetailSection(
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.programDetailMetadata,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        if (description != null) DetailValueText(description.value),
        TokenDetailField(
          label: l10n.programDetailMetadataAccount,
          value: AccountListTile(address: metadata.address),
        ),
        TokenAuthorityField(
          label: l10n.programDetailMetadataAuthority,
          authority: metadata.authority,
        ),
        TokenDetailField(
          label: l10n.programDetailMetadataMutability,
          value: Text(
            metadata.mutable
                ? l10n.programDetailMetadataMutableValue
                : l10n.programDetailMetadataImmutableValue,
          ),
        ),
        ...documentFields(context, metadata),
      ],
    );
  }

  static List<Widget> documentFields(
    BuildContext context,
    ProgramMetadata metadata, {
    String? programVersion,
  }) {
    final l10n = AppLocalizations.of(context);
    return [
      for (final (label, uri) in [
        (l10n.programDetailProjectUrl, metadata.projectUrl),
        (l10n.programDetailSourceCode, metadata.sourceCode),
        (l10n.programDetailSdk, metadata.sdk),
        (l10n.programDetailSecurityPolicy, metadata.policy),
      ])
        if (uri != null)
          TokenDetailField(label: label, value: MetadataUriLink(uri.value)),
      for (final (label, value) in [
        if (programVersionLabel(l10n, metadata.version) != programVersion)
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
          TokenDetailField(label: label, value: DetailValueText(value)),
    ];
  }
}
