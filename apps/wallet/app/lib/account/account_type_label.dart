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
    DataAccountVariant(value: MintAccountVariant()) => (
      l10n.accountKindMint,
      Icons.token_outlined,
    ),
    DataAccountVariant(value: TokenAccountVariant()) => (
      l10n.accountKindToken,
      Icons.account_balance_wallet_outlined,
    ),
    DataAccountVariant(value: TokenMultisigAccountVariant()) => (
      l10n.accountKindTokenMultisig,
      Icons.group_outlined,
    ),
    DataAccountVariant(value: TokenMetadataAccountVariant()) => (
      l10n.accountKindMetadata,
      Icons.description_outlined,
    ),
    DataAccountVariant(value: MplCoreAssetAccountVariant()) => (
      l10n.accountKindMplCoreAsset,
      Icons.image_outlined,
    ),
    DataAccountVariant(value: OtherDataAccountVariant()) => (
      l10n.accountKindData,
      Icons.storage_outlined,
    ),
  };
}
