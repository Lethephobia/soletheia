import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../../account.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../token.dart';
import 'metadata_account_tile.dart';
import 'mint_detail_group.dart';
import 'mint_encoded_field.dart';
import 'mint_interest_bearing_section.dart';
import 'mint_transfer_fee_config_section.dart';

class MintExtensionSection extends StatelessWidget {
  const MintExtensionSection._(this._child, {required this.hasMultipleFields});

  final Widget _child;
  final bool hasMultipleFields;

  @override
  Widget build(BuildContext context) => _child;

  static MintExtensionSection? fromExtension(
    MintExtension extension, {
    required AppLocalizations l10n,
    required MintAccount mint,
    required TokenName? titleName,
    required TokenSymbol? symbol,
  }) {
    final value = switch (extension) {
      KnownMintExtension(:final value) => value,
      UnknownMintExtension() => null,
    };
    if (extension case KnownMintExtension(
      type: MintExtensionType.metadataPointer ||
          MintExtensionType.tokenMetadata,
    )) {
      final pointer = mint.extensionOf(MintExtensionType.metadataPointer);
      if (pointer != null &&
          extension.type == MintExtensionType.tokenMetadata) {
        return null;
      }
      return _metadataSection(
        l10n,
        mint,
        pointer,
        titleName,
        symbol,
      );
    }
    if (value is MintExtensionTransferFeeConfig) {
      return MintExtensionSection._(
        MintTransferFeeConfigSection(mint: mint, config: value, symbol: symbol),
        hasMultipleFields: true,
      );
    }
    if (value is MintExtensionInterestBearingConfig) {
      return MintExtensionSection._(
        MintInterestBearingSection(config: value),
        hasMultipleFields: true,
      );
    }
    final summary = _summary(l10n, value, titleName, symbol);
    final fields = [
      if (summary != null)
        switch (value) {
          MintExtensionTokenGroup() ||
          MintExtensionTokenGroupMember() ||
          MintExtensionScaledUiAmount() => DetailValueText.numbers(summary),
          _ => Text(summary),
        },
      if (value case MintExtensionConfidentialTransferMint(
        :final authority,
        :final auditorElgamalPubkey,
      )) ...[
        TokenAuthorityField(
          label: l10n.mintExtensionConfidentialTransferMintAuthority,
          authority: authority,
        ),
        if (auditorElgamalPubkey != null)
          MintEncodedField(
            label: l10n.mintExtensionAuditorElgamalPubkey,
            value: auditorElgamalPubkey.toBase64(),
          )
        else
          TokenDetailField(
            label: l10n.mintExtensionAuditorElgamalPubkey,
            value: Text(l10n.mintExtensionNoAuditor),
          ),
      ],
      if (value case MintExtensionConfidentialTransferFeeConfig()) ...[
        TokenAuthorityField(
          label: l10n.mintExtensionConfidentialTransferFeeConfigAuthority,
          authority: value.authority,
        ),
        MintEncodedField(
          label: l10n.mintExtensionWithdrawWithheldAuthorityElgamalPubkey,
          value: value.withdrawWithheldAuthorityElgamalPubkey.toBase64(),
        ),
        MintEncodedField(
          label: l10n.mintExtensionConfidentialWithheldAmount,
          value: value.withheldAmount.toBase64(),
        ),
      ],
      if (value case MintExtensionConfidentialMintBurn()) ...[
        MintEncodedField(
          label: l10n.mintExtensionConfidentialSupply,
          value: value.confidentialSupply.toBase64(),
        ),
        MintEncodedField(
          label: l10n.mintExtensionDecryptableSupply,
          value: value.decryptableSupply.toBase64(),
        ),
        MintEncodedField(
          label: l10n.mintExtensionSupplyElgamalPubkey,
          value: value.supplyElgamalPubkey.toBase64(),
        ),
        MintEncodedField(
          label: l10n.mintExtensionPendingBurn,
          value: value.pendingBurn.toBase64(),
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
      if (value case MintExtensionPausable(:final authority))
        TokenAuthorityField(
          label: l10n.mintExtensionPauseAuthority,
          authority: authority,
        ),
      if (value case MintExtensionScaledUiAmount(:final authority))
        TokenAuthorityField(
          label: l10n.mintExtensionScaledUiAmountAuthority,
          authority: authority,
        ),
      if (value case MintExtensionTokenGroup(:final tokenGroup))
        TokenAuthorityField(
          label: l10n.mintExtensionGroupUpdateAuthority,
          authority: tokenGroup.updateAuthority,
        ),
      if (value case MintExtensionTokenGroupMember(:final group))
        AccountListTile(address: group),
    ];
    final heading = switch (extension) {
      KnownMintExtension(:final type) => _heading(l10n, type),
      UnknownMintExtension(:final typeId) => l10n.mintExtensionUnknown(
        typeId.value,
      ),
    };
    return _fromFields(heading, fields);
  }

  static MintExtensionSection? _metadataSection(
    AppLocalizations l10n,
    MintAccount mint,
    KnownMintExtension? pointer,
    TokenName? titleName,
    TokenSymbol? symbol,
  ) {
    final source = mint.metadata?.source;
    final hasPointer = pointer != null || source is MetadataPointerSource;
    final target = switch (pointer?.value) {
      MintExtensionMetadataPointer(:final metadataAddress) => metadataAddress,
      _ => source is MetadataPointerSource ? source.address : null,
    };
    final metadata = mint.extensionOf(MintExtensionType.tokenMetadata)?.value;
    return _fromFields(
      hasPointer ? l10n.mintExtensionMetadataPointerHeading : null,
      [
        if (hasPointer)
          if (target == null)
            Text(l10n.mintExtensionUnsetAddress)
          else
            MetadataAccountTile(mint: mint.address, address: target),
        if (pointer?.value case MintExtensionMetadataPointer(
          authority: final authority?,
        ))
          TokenAuthorityField(
            label: l10n.mintExtensionMetadataPointerAuthority,
            authority: authority,
          ),
        if (metadata case MintExtensionTokenMetadata()) ...[
          if (_summary(l10n, metadata, titleName, symbol) case final summary?)
            DetailValueText(summary),
          if (metadata.updateAuthority case final authority?)
            TokenAuthorityField(
              label: l10n.mintExtensionMetadataUpdateAuthority,
              authority: authority,
            ),
          if (metadata.uri case final uri?) TokenMetadataUriField(uri),
          for (final entry in metadata.additionalMetadata.value.entries)
            TokenDetailField(
              label: entry.key,
              value: DetailValueText(entry.value),
            ),
        ],
      ],
    );
  }

  static MintExtensionSection? _fromFields(
    String? heading,
    List<Widget> fields,
  ) {
    final content = fields.isEmpty
        ? null
        : TokenDetailSection(children: fields);
    final child = heading == null
        ? content
        : MintDetailGroup(heading: heading, child: content);
    return child == null
        ? null
        : MintExtensionSection._(child, hasMultipleFields: fields.length > 1);
  }

  static String? _heading(AppLocalizations l10n, MintExtensionType type) {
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

  static String? _summary(
    AppLocalizations l10n,
    MintExtensionValue? value,
    TokenName? titleName,
    TokenSymbol? titleSymbol,
  ) {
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
        symbol == titleSymbol ? '' : symbol.value,
      )) {
        ('', '') => null,
        ('', final symbol) => symbol,
        (final name, '') => name,
        (final name, final symbol) => l10n.mintExtensionMetadataSummary(
          name,
          symbol,
        ),
      },
      MintExtensionTransferFeeConfig() ||
      MintExtensionInterestBearingConfig() => null,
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
        formatDecimal(tokenGroup.size.value.toString(), l10n.localeName),
        formatDecimal(tokenGroup.maxSize.value.toString(), l10n.localeName),
      ),
      MintExtensionTokenGroupMember(:final memberNumber) =>
        l10n.mintExtensionMemberNumber(memberNumber.value.toString()),
      MintExtensionScaledUiAmount(
        :final multiplier,
        :final newMultiplier,
        :final newMultiplierEffectiveTimestamp,
      ) =>
        multiplier == newMultiplier
            ? l10n.mintExtensionMultiplier(
                formatDecimal(multiplier.value.toString(), l10n.localeName),
              )
            : l10n.mintExtensionMultiplierSchedule(
                formatDecimal(multiplier.value.toString(), l10n.localeName),
                formatDecimal(newMultiplier.value.toString(), l10n.localeName),
                formatDecimal(
                  newMultiplierEffectiveTimestamp.value.toString(),
                  l10n.localeName,
                ),
              ),
      null => null,
    };
  }
}
