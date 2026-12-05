import 'package:application/account.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n.dart';

/// The localized account kind and its leading icon in address references.
(String, IconData) accountTypeLabel(AppLocalizations l10n, Account account) {
  return switch (account) {
    ProgramAccountVariant() => (l10n.accountKindProgram, Icons.code),
    SystemAccountVariant() => (
      l10n.accountKindSystem,
      Icons.account_balance_outlined,
    ),
    MintAccountVariant() => (l10n.accountKindMint, Icons.token_outlined),
    TokenAccountVariant() => (
      l10n.accountKindToken,
      Icons.account_balance_wallet_outlined,
    ),
    TokenMultisigAccountVariant() => (
      l10n.accountKindTokenMultisig,
      Icons.group_outlined,
    ),
    TokenMetadataAccountVariant() => (
      l10n.accountKindMetadata,
      Icons.description_outlined,
    ),
    OtherDataAccountVariant() => (l10n.accountKindData, Icons.storage_outlined),
  };
}
