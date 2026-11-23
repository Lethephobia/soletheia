import 'package:application/token.dart';
import 'package:bs58/bs58.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../token.dart';
import 'token_account_tile.dart';

class TokenDetail extends ConsumerWidget {
  const TokenDetail(
    this.token, {
    super.key,
    required this.info,
    required this.showNameTitle,
  });
  final TokenHolding token;
  final TokenDisplayInfo info;
  final bool showNameTitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final mint = token.mintAccount;
    final metadata = mint.metadata;
    final uri = metadata?.uri;
    final extra = uri == null
        ? null
        : ref.watch(tokenOffchainMetadataProvider(uri)).value;
    Widget heading(String label) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(label, style: theme.textTheme.titleMedium),
      );
    }

    Widget field(String label, String value) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: Text(label, style: theme.textTheme.bodySmall),
            ),
            Expanded(flex: 3, child: Text(value)),
          ],
        ),
      );
    }

    return ListView(
      primary: false,
      key: PageStorageKey(mint.address),
      children: [
        SelectionArea(
          child: Card.filled(
            color: theme.colorScheme.surfaceContainer,
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      TokenAvatar(info),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (showNameTitle)
                              Text(
                                tokenDisplayName(mint.address, info),
                                style: theme.textTheme.headlineMedium,
                              ),
                            Text(
                              tokenAmountLabel(l10n, token, info),
                              style: showNameTitle
                                  ? theme.textTheme.bodyMedium
                                  : theme.textTheme.titleLarge,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (extra?.description case final description?)
                    Text(description.value),
                  const Divider(),
                  heading(l10n.tokenAccountsHeading),
                  Material(
                    color: theme.colorScheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(12),
                    child: Column(
                      children: [
                        for (final account in token.accounts)
                          TokenAccountTile(
                            account: account,
                            decimals: mint.decimals,
                          ),
                      ],
                    ),
                  ),
                  const Divider(),
                  heading(l10n.tokenMintHeading),
                  field(
                    l10n.tokenMintAddress,
                    base58.encode(mint.address.value.bytes),
                  ),
                  field(
                    l10n.tokenProgram,
                    tokenProgramLabel(l10n, mint.program),
                  ),
                  field(l10n.tokenDecimals, mint.decimals.value.toString()),
                  const Divider(),
                  heading(l10n.tokenMetadataHeading),
                  if (metadata == null)
                    Text(l10n.tokenMetadataUnavailable)
                  else ...[
                    field(l10n.tokenMetadataSource, switch (metadata.source) {
                      MetadataPointerSource() => l10n.tokenMetadataPointer,
                      MetaplexSource() => l10n.tokenMetaplexPda,
                    }),
                    field(
                      l10n.tokenMetadataAccount,
                      base58.encode(metadata.source.address.bytes),
                    ),
                    if (metadata.source case MetadataPointerSource(
                      :final ownerProgramId,
                    ))
                      field(
                        l10n.tokenOwnerProgram,
                        base58.encode(ownerProgramId.bytes),
                      ),
                    if (uri != null)
                      field(l10n.tokenMetadataUri, uri.value.toString()),
                    if (extra?.externalUrl case final website?)
                      field(l10n.tokenWebsite, website.value.toString()),
                    if (extra != null && extra.attributes.isNotEmpty)
                      field(
                        l10n.tokenAttributes,
                        extra.attributes
                            .map((attribute) {
                              return l10n.tokenAttributeValue(
                                attribute.traitType.value,
                                attribute.value.value,
                              );
                            })
                            .join('\n'),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
