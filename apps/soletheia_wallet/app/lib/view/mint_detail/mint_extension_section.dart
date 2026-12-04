import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../account.dart';
import '../../l10n.dart';
import '../../token.dart';
import 'metadata_account_tile.dart';
import 'mint_detail_group.dart';
import 'mint_detail_view_model.dart';
import 'mint_transfer_fee_config_section.dart';

class MintExtensionSection extends ConsumerWidget {
  const MintExtensionSection({
    super.key,
    required this.extension,
    required this.mint,
    required this.titleName,
    required this.symbol,
    required this.padding,
  });

  final MintExtension extension;
  final MintAccount mint;
  final TokenName? titleName;
  final TokenSymbol? symbol;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = _content(AppLocalizations.of(context), ref);
    if (content == null) return const SizedBox.shrink();
    return Padding(padding: padding, child: content);
  }

  Widget? _content(AppLocalizations l10n, WidgetRef ref) {
    final value = switch (extension) {
      KnownMintExtension(:final value) => value,
      UnknownMintExtension() => null,
    };
    if (extension case KnownMintExtension(
      type: MintExtensionType.metadataPointer,
    )) {
      final source = mint.metadata?.source;
      final address = switch (value) {
        MintExtensionMetadataPointer(:final metadataAddress) => metadataAddress,
        _ => source is MetadataPointerSource ? source.address : null,
      };
      return MintDetailGroup(
        heading: l10n.mintExtensionMetadataPointerHeading,
        child: TokenDetailSection(
          children: [
            if (address == null)
              Text(l10n.mintExtensionUnsetAddress)
            else
              MetadataAccountTile(mint: mint.address, address: address),
            if (value case MintExtensionMetadataPointer(
              authority: final authority?,
            ))
              TokenAuthorityField(
                label: l10n.mintExtensionMetadataPointerAuthority,
                authority: authority,
              ),
          ],
        ),
      );
    }
    if (value is MintExtensionTransferFeeConfig) {
      return MintTransferFeeConfigSection(
        mint: mint,
        config: value,
        symbol: symbol,
      );
    }
    final summary = _summary(l10n, value);
    final fields = [
      if (summary != null) Text(summary),
      if (value case MintExtensionConfidentialTransferMint(
        :final authority,
        :final auditorElgamalPubkey,
      )) ...[
        TokenAuthorityField(
          label: l10n.mintExtensionConfidentialTransferMintAuthority,
          authority: authority,
        ),
        TokenDetailField(
          label: l10n.mintExtensionAuditorElgamalPubkey,
          value: Text(
            auditorElgamalPubkey?.toBase64() ?? l10n.mintExtensionNoAuditor,
          ),
        ),
      ],
      if (value case MintExtensionConfidentialMintBurn()) ...[
        TokenDetailField(
          label: l10n.mintExtensionConfidentialSupply,
          value: Text(value.confidentialSupply.toBase64()),
        ),
        TokenDetailField(
          label: l10n.mintExtensionDecryptableSupply,
          value: Text(value.decryptableSupply.toBase64()),
        ),
        TokenDetailField(
          label: l10n.mintExtensionSupplyElgamalPubkey,
          value: Text(value.supplyElgamalPubkey.toBase64()),
        ),
        TokenDetailField(
          label: l10n.mintExtensionPendingBurn,
          value: Text(value.pendingBurn.toBase64()),
        ),
      ],
      if (value
          case MintExtensionGroupPointer(groupAddress: final address) ||
              MintExtensionGroupMemberPointer(memberAddress: final address))
        if (address == null)
          Text(l10n.mintExtensionUnsetAddress)
        else if (address == mint.address.value)
          Text(l10n.mintExtensionSelfPointer)
        else
          AccountListTile(address: address),
      if (value
          case MintExtensionTransferHook(programId: final address) ||
              MintExtensionPermanentDelegate(delegate: final address) ||
              MintExtensionMintCloseAuthority(closeAuthority: final address) ||
              MintExtensionPermissionedBurn(authority: final address))
        if (address == null)
          Text(l10n.mintExtensionUnsetAddress)
        else
          AccountListTile(address: address),
      if (value case MintExtensionGroupPointer(authority: final authority?))
        TokenAuthorityField(
          label: l10n.mintExtensionGroupPointerAuthority,
          authority: authority,
        ),
      if (value case MintExtensionGroupMemberPointer(
        authority: final authority?,
      ))
        TokenAuthorityField(
          label: l10n.mintExtensionGroupMemberPointerAuthority,
          authority: authority,
        ),
      if (value case MintExtensionTransferHook(authority: final authority?))
        TokenAuthorityField(
          label: l10n.mintExtensionTransferHookAuthority,
          authority: authority,
        ),
      if (value case MintExtensionTokenGroupMember(:final group))
        AccountListTile(address: group),
      if (value case MintExtensionTokenMetadata(
        updateAuthority: final authority?,
      ))
        TokenAuthorityField(
          label: l10n.mintExtensionMetadataUpdateAuthority,
          authority: authority,
        ),
      if (value case MintExtensionTokenMetadata(uri: final uri?))
        TokenMetadataUriField(
          uri,
          document: ref.watch(
            mintDetailViewModelProvider(mint)
                .select((state) => state.inlineMetadataJson),
          ),
        ),
      if (value case MintExtensionTokenMetadata(:final additionalMetadata))
        for (final entry in additionalMetadata.value.entries)
          TokenDetailField(label: entry.key, value: Text(entry.value)),
    ];
    final content = fields.isEmpty
        ? null
        : TokenDetailSection(children: fields);
    final heading = switch (extension) {
      KnownMintExtension(:final type) => _heading(l10n, type),
      UnknownMintExtension(:final typeId) => l10n.mintExtensionUnknown(
        typeId.value,
      ),
    };
    if (heading == null) return content;
    return MintDetailGroup(heading: heading, child: content);
  }

  String? _heading(AppLocalizations l10n, MintExtensionType type) {
    return switch (type) {
      MintExtensionType.transferFeeConfig =>
        l10n.mintExtensionTransferFeeConfigHeading,
      MintExtensionType.mintCloseAuthority =>
        l10n.mintExtensionMintCloseAuthorityHeading,
      MintExtensionType.confidentialTransferMint =>
        l10n.mintExtensionConfidentialTransferMintHeading,
      MintExtensionType.defaultAccountState =>
        l10n.mintExtensionDefaultAccountStateHeading,
      MintExtensionType.nonTransferable =>
        l10n.mintExtensionNonTransferableHeading,
      MintExtensionType.interestBearingConfig =>
        l10n.mintExtensionInterestBearingConfigHeading,
      MintExtensionType.permanentDelegate =>
        l10n.mintExtensionPermanentDelegateHeading,
      MintExtensionType.transferHook => l10n.mintExtensionTransferHookHeading,
      MintExtensionType.confidentialTransferFeeConfig =>
        l10n.mintExtensionConfidentialTransferFeeConfigHeading,
      MintExtensionType.metadataPointer =>
        l10n.mintExtensionMetadataPointerHeading,
      MintExtensionType.tokenMetadata => null,
      MintExtensionType.groupPointer => l10n.mintExtensionGroupPointerHeading,
      MintExtensionType.tokenGroup => l10n.mintExtensionTokenGroupHeading,
      MintExtensionType.groupMemberPointer =>
        l10n.mintExtensionGroupMemberPointerHeading,
      MintExtensionType.tokenGroupMember =>
        l10n.mintExtensionTokenGroupMemberHeading,
      MintExtensionType.confidentialMintBurn =>
        l10n.mintExtensionConfidentialMintBurnHeading,
      MintExtensionType.scaledUiAmount =>
        l10n.mintExtensionScaledUiAmountHeading,
      MintExtensionType.pausable => l10n.mintExtensionPausableHeading,
      MintExtensionType.permissionedBurn =>
        l10n.mintExtensionPermissionedBurnHeading,
    };
  }

  String? _summary(AppLocalizations l10n, MintExtensionValue? value) {
    return switch (value) {
      MintExtensionMetadataPointer() ||
      MintExtensionGroupPointer() ||
      MintExtensionGroupMemberPointer() ||
      MintExtensionTransferHook() ||
      MintExtensionPermanentDelegate() ||
      MintExtensionMintCloseAuthority() ||
      MintExtensionNonTransferable() ||
      MintExtensionConfidentialMintBurn() ||
      MintExtensionPermissionedBurn() => null,
      MintExtensionTokenMetadata(:final name, :final symbol) => switch ((
        name == titleName ? '' : name.value,
        symbol == this.symbol ? '' : symbol.value,
      )) {
        ('', '') => null,
        ('', final symbol) => symbol,
        (final name, '') => name,
        (final name, final symbol) => l10n.mintExtensionMetadataSummary(
          name,
          symbol,
        ),
      },
      MintExtensionTransferFeeConfig() => null,
      MintExtensionInterestBearingConfig(:final currentRate) =>
        l10n.mintExtensionInterestRate(
          currentRate.value,
          currentRate.toPercentageString(),
        ),
      MintExtensionDefaultAccountState(:final state) => switch (state) {
        DefaultTokenAccountState.initialized => l10n.mintExtensionInitialized,
        DefaultTokenAccountState.frozen => l10n.mintExtensionFrozen,
      },
      MintExtensionConfidentialTransferMint(:final autoApproveNewAccounts) =>
        autoApproveNewAccounts
            ? l10n.mintExtensionAutomaticApproval
            : l10n.mintExtensionManualApproval,
      MintExtensionConfidentialTransferFeeConfig(:final harvestToMintEnabled) =>
        harvestToMintEnabled
            ? l10n.mintExtensionHarvestEnabled
            : l10n.mintExtensionHarvestDisabled,
      MintExtensionPausable(:final paused) =>
        paused ? l10n.mintExtensionPaused : l10n.mintExtensionNotPaused,
      MintExtensionTokenGroup(:final tokenGroup) => l10n.mintExtensionGroup(
        tokenGroup.size.value.toString(),
        tokenGroup.maxSize.value.toString(),
      ),
      MintExtensionTokenGroupMember(:final memberNumber) =>
        l10n.mintExtensionMemberNumber(memberNumber.value.toString()),
      MintExtensionScaledUiAmount(
        :final multiplier,
        :final newMultiplier,
        :final newMultiplierEffectiveTimestamp,
      ) =>
        multiplier == newMultiplier
            ? l10n.mintExtensionMultiplier(multiplier.value.toString())
            : l10n.mintExtensionMultiplierSchedule(
                multiplier.value.toString(),
                newMultiplier.value.toString(),
                newMultiplierEffectiveTimestamp.value.toString(),
              ),
      null => null,
    };
  }
}
