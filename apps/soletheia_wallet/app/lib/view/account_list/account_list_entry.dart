import 'package:application/account.dart';
import 'package:collection/collection.dart';

class AccountListEntry {
  const AccountListEntry._({required this.accounts});

  Account get representative => accounts.first;
  final List<Account> accounts;

  static List<AccountListEntry> group(List<Account> accounts) {
    final groups = accounts.groupListsBy<Object>(
      (account) => account.mnemonicDerivation?.mnemonicId ?? account.address,
    );
    return [
      for (final members in groups.values)
        AccountListEntry._(
          accounts: List.unmodifiable(members.sorted(_comparePaths)),
        ),
    ];
  }

  // Only mnemonic groups can have more than one member.
  static int _comparePaths(Account first, Account next) {
    return compareNatural(
      first.mnemonicDerivation!.derivationPath.value,
      next.mnemonicDerivation!.derivationPath.value,
    );
  }
}
