import 'dart:async';
import 'dart:math' as math;

import 'package:collection/collection.dart';

import 'get_multiple_accounts.dart';
import 'json_rpc_account_data.dart';
import 'json_rpc_client.dart';

/// Combines concurrent reads with compatible encoding and commitment on this endpoint.
class JsonRpcAccountBatch {
  JsonRpcAccountBatch(this._client);

  final JsonRpcClient _client;
  final _pending = <(String, int?), Map<String, _PendingAccount>>{};

  Future<({int slot, Map<String, JsonRpcAccountData?> accounts})> read(
    Iterable<String> addresses, {
    required String commitment,
    required int minContextSlot,
    int? dataLength,
  }) async {
    final keys = addresses.toSet();
    if (keys.isEmpty) {
      return (slot: minContextSlot, accounts: <String, JsonRpcAccountData?>{});
    }
    final options = (commitment, dataLength);
    final pending = _pending.putIfAbsent(options, () {
      Timer.run(() => _flush(options));
      return {};
    });
    final responses = await Future.wait(
      keys.map((key) {
        final request = pending.putIfAbsent(key, _PendingAccount.new);
        request.minSlot = math.max(request.minSlot, minContextSlot);
        return request.result.future;
      }),
    );
    return (
      slot: responses.fold(minContextSlot, (slot, r) => math.max(slot, r.slot)),
      accounts: Map.fromIterables(keys, responses.map((r) => r.account)),
    );
  }

  Future<void> _flush((String, int?) options) async {
    final pending = _pending.remove(options)!;
    for (final keys in pending.keys.slices(GetMultipleAccounts.maxAddresses)) {
      try {
        final minSlot = keys
            .map((key) => pending[key]!.minSlot)
            .reduce(math.max);
        final snapshot = (await _client.call(
          GetMultipleAccounts(
            keys,
            minSlot,
            commitment: options.$1,
            dataLength: options.$2,
          ),
        )).result;
        for (final key in keys) {
          pending[key]!.result.complete((
            slot: snapshot.slot,
            account: snapshot.accounts[key],
          ));
        }
      } on Object catch (error, stack) {
        for (final key in keys) {
          pending[key]!.result.completeError(error, stack);
        }
      }
    }
  }
}

class _PendingAccount {
  var minSlot = 0;
  final result = Completer<({int slot, JsonRpcAccountData? account})>();
}
