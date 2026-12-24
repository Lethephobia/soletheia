import 'dart:async';

import '../account/account_address.dart';
import 'fungible_token_holding.dart';
import 'fungible_token_holding_reader.dart';
import 'mint_account.dart';
import 'mint_account_address.dart';
import 'mint_account_reader.dart';
import 'token_account.dart';
import 'token_account_reader.dart';

class DefaultFungibleTokenHoldingReader implements FungibleTokenHoldingReader {
  const DefaultFungibleTokenHoldingReader(this.accountReader, this.mintReader);

  final TokenAccountReader accountReader;
  final MintAccountReader mintReader;

  @override
  Stream<List<FungibleTokenHolding>> watchByOwner(AccountAddress owner) {
    late StreamController<List<FungibleTokenHolding>> controller;
    late StreamSubscription<List<TokenAccount>> accountsSubscription;
    StreamSubscription<Map<MintAccountAddress, MintAccount>>? mintSubscription;
    var groups = <MintAccountAddress, List<TokenAccount>>{};
    var mints = <MintAccountAddress>{};
    Map<MintAccountAddress, MintAccount>? mintAccounts = {};

    void emit() {
      final snapshot = mintAccounts;
      if (snapshot == null) return;
      controller.add([
        for (final entry in groups.entries)
          if (snapshot[entry.key] case final mint? when !mint.isNonFungible)
            FungibleTokenHolding(mintAccount: mint, accounts: entry.value),
      ]);
    }

    void onAccounts(List<TokenAccount> value) {
      groups = {};
      for (final account in value) {
        (groups[account.mint] ??= []).add(account);
      }
      final next = groups.keys.toSet();
      final changed = next.length != mints.length || !mints.containsAll(next);
      if (next.isEmpty) {
        mintAccounts = {};
      } else if (!mints.containsAll(next)) {
        mintAccounts = null;
      }
      emit();
      if (!changed) return;
      mints = next;
      unawaited(mintSubscription?.cancel());
      mintSubscription = null;
      if (next.isEmpty) return;
      mintSubscription = mintReader
          .watchMany(Set.unmodifiable(next))
          .listen(
            (snapshot) {
              if (!identical(mints, next)) return;
              mintAccounts = Map.of(snapshot);
              emit();
            },
            onError: (Object error, StackTrace stack) {
              if (identical(mints, next)) controller.addError(error, stack);
            },
          );
    }

    controller = StreamController(
      onListen: () {
        accountsSubscription = accountReader
            .watchByOwner(owner)
            .listen(
              onAccounts,
              onError: controller.addError,
              onDone: () async {
                await mintSubscription?.cancel();
                await controller.close();
              },
            );
      },
      onCancel: () async {
        await Future.wait([
          accountsSubscription.cancel(),
          if (mintSubscription case final sub?) sub.cancel(),
        ]);
      },
    );
    return controller.stream;
  }
}
