import 'package:application/program.dart';
import 'package:material_ui/material_ui.dart';

import '../../account.dart';
import '../../l10n.dart';
import '../../responsive.dart';
import '../../token.dart';

class ProgramAccountSection extends StatelessWidget {
  const ProgramAccountSection({super.key, required this.account});

  final ProgramAccount account;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TokenDetailSection(
      children: [
        SolBalanceField(lamports: account.lamports),
        TokenDetailField(
          label: account is BuiltinProgramAccount
              ? l10n.programDetailOwnerProgramId
              : l10n.programDetailOwnerProgram,
          value: switch (account) {
            BuiltinProgramAccount() => CopyableAddress(
              address: ProgramAccount.nativeLoaderId.toBase58(),
              copyTooltip: l10n.programDetailCopyOwnerProgramId,
              copiedMessage: l10n.programDetailOwnerProgramIdCopied,
            ),
            DeployedProgramAccount(:final owner) => AccountListTile(
              address: owner,
            ),
          },
        ),
        if (account case DeployedProgramAccount(programData: final data?)) ...[
          TokenDetailField(
            label: l10n.programDetailProgramData,
            value: AccountListTile(address: data.programdataAddress),
          ),
          TokenDetailField(
            label: l10n.programDetailDeploymentSlot,
            value: DetailValueText(
              formatDecimal(data.slot.toString(), l10n.localeName),
            ),
          ),
          if (data.upgradeAuthorityAddress case final address?)
            TokenDetailField(
              label: l10n.programDetailUpgradeAuthority,
              value: AccountListTile(address: address),
            )
          else
            TokenDetailField(
              label: l10n.programDetailUpgradeAuthority,
              value: Text(l10n.programDetailNoUpgradeAuthority),
            ),
        ],
      ],
    );
  }
}
