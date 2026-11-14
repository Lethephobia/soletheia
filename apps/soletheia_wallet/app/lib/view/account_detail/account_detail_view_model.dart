import 'package:application/account.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../account.dart';

import 'account_deletion_status.dart';

part 'account_detail_view_model.g.dart';

@riverpod
class AccountDetailViewModel extends _$AccountDetailViewModel {
  @override
  AccountDeletionStatus build(String address) => AccountDeletionStatus.idle;

  Future<void> deleteAccount(AccountAddress target) async {
    if (state == AccountDeletionStatus.deleting) return;
    state = AccountDeletionStatus.deleting;
    try {
      final selection = ref.read(currentAccountAddressProvider.notifier);
      final empty = await ref.read(accountDeleterProvider).delete(target);
      await selection.restore();
      if (ref.mounted) {
        state = empty
            ? AccountDeletionStatus.emptied
            : AccountDeletionStatus.deleted;
      }
    } on Exception {
      if (ref.mounted) state = AccountDeletionStatus.failed;
    }
  }
}
