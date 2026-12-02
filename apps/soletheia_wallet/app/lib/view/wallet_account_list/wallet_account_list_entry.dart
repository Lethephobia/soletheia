import 'package:application/mnemonic.dart';
import 'package:application/wallet_account.dart';
import 'package:bs58/bs58.dart';
import 'package:collection/collection.dart';

class WalletAccountListEntry {
  const WalletAccountListEntry._({
    required this.mnemonicId,
    required this.walletAccounts,
  });

  final MnemonicId? mnemonicId;
  final List<WalletAccount> walletAccounts;

  String? get encodedMnemonicId {
    final id = mnemonicId;
    return id == null ? null : base58.encode(id.bytes);
  }

  static List<WalletAccountListEntry> group(
    List<WalletAccount> walletAccounts,
  ) {
    final groups = walletAccounts.groupListsBy<MnemonicId?>(
      (walletAccount) => walletAccount.mnemonicDerivation?.mnemonicId,
    );
    return [
      for (final id in groups.keys.nonNulls)
        WalletAccountListEntry._(
          mnemonicId: id,
          walletAccounts: List.unmodifiable(groups[id]!.sorted(_comparePaths)),
        ),
      if (groups[null] case final imported?)
        WalletAccountListEntry._(
          mnemonicId: null,
          walletAccounts: List.unmodifiable(imported),
        ),
    ];
  }

  static int _comparePaths(WalletAccount first, WalletAccount next) {
    return compareNatural(
      first.mnemonicDerivation!.derivationPath.value,
      next.mnemonicDerivation!.derivationPath.value,
    );
  }
}
