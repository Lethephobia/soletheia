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
        _summary(l10n, type, value),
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

  String? _summary(
    AppLocalizations l10n,
    MintExtensionType type,
    MintExtensionValue? value,
  ) {
    return switch (value) {
      MintExtensionAddress(:final address) => switch (type) {
        MintExtensionType.metadataPointer ||
        MintExtensionType.groupPointer ||
        MintExtensionType.groupMemberPointer when address == mint.value =>
          l10n.mintExtensionSelfPointer,
        _ => address?.toBase58() ?? l10n.mintExtensionUnsetAddress,
      },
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
      MintExtensionTransferFee(:final epoch, :final basisPoints) =>
        l10n.mintExtensionTransferFee(basisPoints, epoch.toString()),
      MintExtensionInterestRate(:final basisPoints) =>
        l10n.mintExtensionInterestRate(basisPoints),
      MintExtensionDefaultState(:final frozen) =>
        frozen ? l10n.mintExtensionFrozen : l10n.mintExtensionInitialized,
      MintExtensionAutoApproval(:final enabled) =>
        enabled
            ? l10n.mintExtensionAutomaticApproval
            : l10n.mintExtensionManualApproval,
      MintExtensionHarvestToMint(:final enabled) =>
        enabled
            ? l10n.mintExtensionHarvestEnabled
            : l10n.mintExtensionHarvestDisabled,
      MintExtensionPausable(:final paused) =>
        paused ? l10n.mintExtensionPaused : l10n.mintExtensionNotPaused,
      MintExtensionGroup(:final size, :final maxSize) =>
        l10n.mintExtensionGroup(size.toString(), maxSize.toString()),
      MintExtensionGroupMember(:final group, :final number) =>
        l10n.mintExtensionGroupMember(number.toString(), group.toBase58()),
      MintExtensionScale(
        :final multiplier,
        :final nextMultiplier,
        :final effectiveTimestamp,
      ) =>
        multiplier == nextMultiplier
            ? l10n.mintExtensionMultiplier(multiplier.toString())
            : l10n.mintExtensionMultiplierSchedule(
                multiplier.toString(),
                nextMultiplier.toString(),
                effectiveTimestamp.toString(),
              ),
      null => null,
    };
  }
}
