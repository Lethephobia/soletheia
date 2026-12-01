import 'package:application/token.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';

class MintExtensionTile extends StatelessWidget {
  const MintExtensionTile({
    super.key,
    required this.extension,
    required this.mint,
  });

  final MintExtension extension;
  final MintAccountAddress mint;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (title, summary) = switch (extension) {
      KnownMintExtension(:final type, :final value) => (
        type.protocolName,
        _summary(l10n, value),
      ),
      UnknownMintExtension(:final typeId) => (
        l10n.mintExtensionUnknown(typeId),
        null,
      ),
    };
    return ListTile(
      title: Text(title),
      subtitle: summary == null ? null : Text(summary),
    );
  }

  String? _summary(AppLocalizations l10n, MintExtensionValue? value) {
    return switch (value) {
      MintExtensionMetadataPointer(metadataAddress: final address) ||
      MintExtensionGroupPointer(groupAddress: final address) ||
      MintExtensionGroupMemberPointer(memberAddress: final address) =>
        address == mint.value
            ? l10n.mintExtensionSelfPointer
            : address?.toBase58() ?? l10n.mintExtensionUnsetAddress,
      MintExtensionTransferHook(programId: final address) ||
      MintExtensionPermanentDelegate(delegate: final address) ||
      MintExtensionMintCloseAuthority(closeAuthority: final address) ||
      MintExtensionPermissionedBurn(
        authority: final address,
      ) => address?.toBase58() ?? l10n.mintExtensionUnsetAddress,
      MintExtensionMetadata(:final name, :final symbol) => switch ((
        name.value,
        symbol.value,
      )) {
        ('', '') => null,
        ('', final symbol) => symbol,
        (final name, '') => name,
        (final name, final symbol) => l10n.mintExtensionMetadataSummary(
          name,
          symbol,
        ),
      },
      MintExtensionTransferFee(:final epoch, :final transferFeeBasisPoints) =>
        l10n.mintExtensionTransferFee(transferFeeBasisPoints, epoch.toString()),
      MintExtensionInterestRate(:final currentRate) =>
        l10n.mintExtensionInterestRate(currentRate),
      MintExtensionDefaultState(:final frozen) =>
        frozen ? l10n.mintExtensionFrozen : l10n.mintExtensionInitialized,
      MintExtensionAutoApproval(:final autoApproveNewAccounts) =>
        autoApproveNewAccounts
            ? l10n.mintExtensionAutomaticApproval
            : l10n.mintExtensionManualApproval,
      MintExtensionHarvestToMint(:final harvestToMintEnabled) =>
        harvestToMintEnabled
            ? l10n.mintExtensionHarvestEnabled
            : l10n.mintExtensionHarvestDisabled,
      MintExtensionPausable(:final paused) =>
        paused ? l10n.mintExtensionPaused : l10n.mintExtensionNotPaused,
      MintExtensionGroup(:final size, :final maxSize) =>
        l10n.mintExtensionGroup(size.toString(), maxSize.toString()),
      MintExtensionGroupMember(:final group, :final memberNumber) =>
        l10n.mintExtensionGroupMember(
          memberNumber.toString(),
          group.toBase58(),
        ),
      MintExtensionScale(
        :final multiplier,
        :final newMultiplier,
        :final newMultiplierEffectiveTimestamp,
      ) =>
        multiplier == newMultiplier
            ? l10n.mintExtensionMultiplier(multiplier.toString())
            : l10n.mintExtensionMultiplierSchedule(
                multiplier.toString(),
                newMultiplier.toString(),
                newMultiplierEffectiveTimestamp.toString(),
              ),
      null => null,
    };
  }
}
