import 'dart:async';

import '../account/account_address.dart';
import 'fungible_token_holding.dart';
import 'fungible_token_holding_reader.dart';
import 'fungible_token_holding_request.dart';
import 'fungible_token_holding_window.dart';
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
  Stream<FungibleTokenHoldingWindow> watchByOwner(
    AccountAddress owner, {
    Stream<FungibleTokenHoldingRequest>? requests,
    FungibleTokenHoldingWindow? previous,
  }) {
    late StreamController<FungibleTokenHoldingWindow> controller;
    late StreamSubscription<List<TokenAccount>> accounts;
    StreamSubscription<FungibleTokenHoldingRequest>? demand;
    final groups = <MintAccountAddress, List<TokenAccount>>{};
    final watches =
        <
          Set<MintAccountAddress>,
          StreamSubscription<Map<MintAccountAddress, MintAccount>>
        >{};
    final resolved = <MintAccountAddress, MintAccount?>{};
    final included = <MintAccountAddress>{...?previous?.inspected};
    final reload = <MintAccountAddress>{};
    var ready = false;
    var pageCount = previous?.pageCount ?? 1;
    MintAccountAddress? cursor;
    var emitted = false;

    void update() {
      if (!ready || controller.isClosed || !controller.hasListener) return;
      final limit = pageCount * FungibleTokenHoldingWindow.pageSize;
      final entries = <FungibleTokenHolding>[
        for (final group in groups.entries)
          if (resolved[group.key] case final mint? when !mint.isNonFungible)
            FungibleTokenHolding(mintAccount: mint, accounts: group.value),
      ];
      final watched = watches.keys.expand((batch) => batch).toSet();
      final loading = watched.any((key) => !resolved.containsKey(key));
      final remaining = groups.keys.where((key) => !watched.contains(key));
      final more = remaining.isNotEmpty;
      final batch = <MintAccountAddress>{
        ...reload,
        for (final key in included)
          if (groups.containsKey(key) && !watched.contains(key)) key,
      };
      if (!loading && more && (requests == null || entries.length < limit)) {
        batch.addAll(
          requests == null
              ? remaining
              : remaining.take(FungibleTokenHoldingWindow.pageSize),
        );
      }
      reload.clear();
      if (batch.isNotEmpty) {
        final keys = Set<MintAccountAddress>.unmodifiable(batch);
        watches[keys] = mintReader.watchMany(keys).listen((snapshot) {
          if (!watches.containsKey(keys)) return;
          for (final key in keys) {
            resolved[key] = snapshot[key];
          }
          update();
        }, onError: controller.addError);
      }

      final waiting = loading || batch.isNotEmpty;
      if (waiting && !emitted) return;
      final visible = requests == null ? entries : entries.take(limit).toList();
      final overflow = entries.skip(visible.length);
      final hasNext =
          more ||
          overflow.any(
            (entry) => !included.contains(entry.mintAccount.address),
          );
      cursor = !waiting && hasNext && visible.isNotEmpty
          ? visible.last.mintAccount.address
          : null;
      emitted = true;
      controller.add(
        FungibleTokenHoldingWindow(
          entries: [
            ...visible,
            for (final entry in overflow)
              if (included.contains(entry.mintAccount.address)) entry,
          ],
          nextCursor: cursor,
          pageCount: pageCount,
          isLoadingMore: waiting,
          inspected: {
            for (final key in included)
              if (!groups.containsKey(key) || resolved.containsKey(key)) key,
          },
        ),
      );
    }

    void onAccounts(List<TokenAccount> snapshot) {
      ready = true;
      final next = <MintAccountAddress, List<TokenAccount>>{};
      for (final account in snapshot) {
        (next[account.mint] ??= []).add(account);
      }
      // Keep the order stable when another token account for a mint appears.
      groups.removeWhere((key, _) => !next.containsKey(key));
      groups.addAll(next);
      for (final batch in watches.keys.toList()) {
        if (batch.every(groups.containsKey)) continue;
        unawaited(watches.remove(batch)!.cancel());
        for (final key in batch) {
          if (groups.containsKey(key)) {
            reload.add(key);
          } else {
            resolved.remove(key);
          }
        }
      }
      update();
    }

    controller = StreamController(
      onListen: () {
        demand = requests?.listen((request) {
          switch (request) {
            case MoreFungibleTokenHoldings(cursor: final boundary)
                when boundary == cursor:
              pageCount++;
            case IncludeFungibleTokenHolding(:final mint):
              if (!included.add(mint)) return;
            case MoreFungibleTokenHoldings():
              return;
          }
          update();
        });
        accounts = accountReader
            .watchByOwner(owner)
            .listen(
              onAccounts,
              onError: controller.addError,
              onDone: () {
                if (requests == null && watches.isEmpty) {
                  unawaited(controller.close());
                }
              },
            );
      },
      onCancel: () async {
        await Future.wait([
          accounts.cancel(),
          if (demand != null) demand!.cancel(),
          for (final watch in watches.values) watch.cancel(),
        ]);
      },
    );
    return controller.stream;
  }
}
