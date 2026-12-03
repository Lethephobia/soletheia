import 'package:application/account.dart';
import 'package:application/program.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n.dart';
import '../../token.dart';
import 'program_detail_view_model.dart';
import 'program_read_failure.dart';

class ProgramAccountSection extends ConsumerWidget {
  const ProgramAccountSection({super.key, required this.programId});

  final String programId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = programDetailViewModelProvider(programId);
    final state = ref.watch(provider.select((state) => state.account));
    return switch (state) {
      AsyncLoading() => const LinearProgressIndicator(),
      AsyncError() => ProgramReadFailure(
        message: l10n.programDetailAccountFailure,
        onRetry: ref.read(provider.notifier).retryAccount,
      ),
      AsyncData(value: null) => Text(l10n.programDetailAccountMissing),
      AsyncData(:final value?) => TokenDetailSection(
        children: [
          TokenDetailAddressField(
            label: l10n.programDetailOwner,
            address: value.owner,
            copyTooltip: l10n.programDetailCopyOwner,
            copiedMessage: l10n.accountAddressCopied,
          ),
          TokenDetailField(
            label: l10n.programDetailExecutable,
            value: Text(
              value.executable ? l10n.programDetailYes : l10n.programDetailNo,
            ),
          ),
          if (value case ProgramAccountVariant(
            value: ProgramAccount(programData: final data?),
          )) ...[
            TokenDetailAddressField(
              label: l10n.programDetailProgramData,
              address: data.programdataAddress,
              copyTooltip: l10n.programDetailCopyProgramData,
              copiedMessage: l10n.accountAddressCopied,
            ),
            TokenDetailField(
              label: l10n.programDetailDeploymentSlot,
              value: Text(data.slot.toString()),
            ),
            if (data.upgradeAuthorityAddress case final address?)
              TokenDetailAddressField(
                label: l10n.programDetailUpgradeAuthority,
                address: address,
                copyTooltip: l10n.programDetailCopyUpgradeAuthority,
                copiedMessage: l10n.accountAddressCopied,
              )
            else
              TokenDetailField(
                label: l10n.programDetailUpgradeAuthority,
                value: Text(l10n.programDetailNoUpgradeAuthority),
              ),
          ],
        ],
      ),
    };
  }
}
