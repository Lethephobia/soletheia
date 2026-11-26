import 'package:application/account.dart';
import 'package:application/mnemonic.dart';
import 'package:bs58/bs58.dart';
import 'package:collection/collection.dart';

class AccountListEntry {
  const AccountListEntry._({required this.mnemonicId, required this.accounts});

  final MnemonicId? mnemonicId;
  final List<Account> accounts;

  String? get encodedMnemonicId {
    final id = mnemonicId;
    return id == null ? null : base58.encode(id.bytes);
  }

  static List<AccountListEntry> group(List<Account> accounts) {
    final groups = accounts.groupListsBy<MnemonicId?>(
      (account) => account.mnemonicDerivation?.mnemonicId,
    );
    return [
      for (final id in groups.keys.nonNulls)
        AccountListEntry._(
          mnemonicId: id,
          accounts: List.unmodifiable(groups[id]!.sorted(_comparePaths)),
        ),
      if (groups[null] case final imported?)
        AccountListEntry._(
          mnemonicId: null,
          accounts: List.unmodifiable(imported),
        ),
    ];
  }

  static int _comparePaths(Account first, Account next) {
    return compareNatural(
      first.mnemonicDerivation!.derivationPath.value,
      next.mnemonicDerivation!.derivationPath.value,
    );
  }
}
