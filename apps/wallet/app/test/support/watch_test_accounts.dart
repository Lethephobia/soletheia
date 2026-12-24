import 'dart:async';

import 'package:application/application.dart';

Stream<Map<AccountAddress, Account?>> watchTestAccounts(
  Set<AccountAddress> addresses,
  Stream<Account?> Function(AccountAddress) watch,
) {
  return Stream.multi((controller) {
    final results = <AccountAddress, Account?>{};
    var remaining = addresses.length;
    final subscriptions = [
      for (final address in addresses)
        watch(address).listen(
          (value) {
            results[address] = value;
            if (results.length == addresses.length) {
              controller.add(Map.of(results));
            }
          },
          onError: controller.addError,
          onDone: () {
            if (--remaining == 0) controller.close();
          },
        ),
    ];
    controller.onCancel = () async {
      for (final subscription in subscriptions) {
        await subscription.cancel();
      }
    };
  });
}
