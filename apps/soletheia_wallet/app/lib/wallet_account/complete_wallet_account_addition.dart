import 'package:application/wallet_account.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../retry/retry_backoff.dart';
import 'current_wallet_account_address.dart';

/// Keys already exist. Resume only the unfinished save or selection step.
Future<void> completeWalletAccountAddition(
  Ref ref,
  WalletAccount account, {
  Future<void> Function(WalletAccount)? retrySave,
  bool select = true,
}) async {
  var attempt = 0;
  while (retrySave != null) {
    if (!await RetryBackoff.wait(ref, attempt++)) return;
    try {
      await retrySave(account);
      break;
    } on Exception {
      // The address is the primary key, so saving the same record is idempotent.
    }
  }

  if (!select) return;
  attempt = 0;
  while (ref.mounted) {
    try {
      await ref
          .read(currentWalletAccountAddressProvider.notifier)
          .select(account.address);
      return;
    } on Exception {
      if (!await RetryBackoff.wait(ref, attempt++)) return;
    }
  }
}
