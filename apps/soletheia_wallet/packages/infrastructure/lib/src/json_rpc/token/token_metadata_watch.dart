import 'dart:async';

import 'package:application/token.dart';
import 'package:bs58/bs58.dart';
import 'package:collection/collection.dart';

import '../json_rpc_client.dart';
import '../json_rpc_subscription_event.dart';
import '../json_rpc_watch.dart';
import '../json_rpc_web_socket_client.dart';
import 'balance_slot_subscription.dart';
import 'get_multiple_accounts.dart';
import 'json_rpc_token_metadata_reader_config.dart';
import 'metadata_account.dart';
import 'token_balance_rpc.dart';

class TokenMetadataWatch {
  TokenMetadataWatch(this.client, this.socket, this.config, this.mints);

  final JsonRpcClient client;
  final JsonRpcWebSocketClient socket;
  final JsonRpcTokenMetadataReaderConfig config;
  final Set<MintAccountAddress> mints;
  late final _addresses = {
    for (final mint in mints) mint: base58.encode(mint.value.bytes),
  };
  late final _pdaFuture = Future.wait(
    mints.map(MetadataAccount.metaplexAddress),
  );
  final _accounts = <String, MetadataAccount?>{};
  final _dirty = <String>{};
  var _slot = 0;
  var _subscribed = <String>{};
  StreamSubscription<JsonRpcSubscriptionEvent<String, int>>? _subscription;
  late final _events = StreamController<JsonRpcSubscriptionEvent<String, int>>(
    onCancel: () async {
      _stopped = true;
      await _subscription?.cancel();
    },
  );
  bool _stopped = false;

  Stream<Map<MintAccountAddress, TokenMetadata>> get stream {
    return JsonRpcWatch<Map<MintAccountAddress, TokenMetadata>>(
          refreshInterval: config.refreshInterval,
        )
        .watch<String, int>(
          events: _events.stream,
          onNotification: (address, slot) {
            _dirty.add(address);
            if (slot > _slot) _slot = slot;
          },
          read: _read,
        )
        .distinct(
          const MapEquality<MintAccountAddress, TokenMetadata>().equals,
        );
  }

  Future<void> _subscribe(Set<String> addresses) async {
    if (_stopped ||
        const SetEquality<String>().equals(_subscribed, addresses)) {
      return;
    }
    await _subscription?.cancel();
    if (_stopped) return;
    _subscribed = addresses;
    _subscription = socket
        .subscribe({
          for (final address in addresses)
            address: BalanceSlotSubscription.account(
              address,
              commitment: TokenBalanceRpc.commitment,
            ),
        })
        .listen(_events.add, onError: _events.addError);
  }

  Future<void> _fetch(Iterable<String> addresses) async {
    for (final chunk in addresses.slices(GetMultipleAccounts.maxAddresses)) {
      if (_stopped) return;
      final response = await client.call(GetMultipleAccounts(chunk, _slot));
      _accounts.addAll(response.result);
    }
  }

  Future<Map<MintAccountAddress, TokenMetadata>> _read({
    required bool refreshAll,
  }) async {
    final dirty = Set.of(_dirty);
    _dirty.clear();
    try {
      final pdas = Map<MintAccountAddress, String>.fromIterables(
        mints,
        await _pdaFuture,
      );
      final base = {..._addresses.values, ...pdas.values};
      await _fetch(refreshAll ? base : base.intersection(dirty));
      final pointers = {
        for (final address in _addresses.values) ?_accounts[address]?.pointer,
      };
      final external = pointers.difference(base);
      await _subscribe({...base, ...external});
      await _fetch(
        external.where(
          (address) =>
              refreshAll ||
              dirty.contains(address) ||
              !_accounts.containsKey(address),
        ),
      );
      _accounts.removeWhere(
        (address, _) => !base.contains(address) && !external.contains(address),
      );
      final result = <MintAccountAddress, TokenMetadata>{};
      for (final mint in mints) {
        final pointer = _accounts[_addresses[mint]]?.pointer;
        final fallback = _accounts[pdas[mint]];
        final metadata =
            _accounts[pointer]?.read(mint) ??
            (fallback?.owner == MetadataAccount.metaplex
                ? fallback?.read(mint)
                : null);
        if (metadata != null) result[mint] = metadata;
      }
      return Map.unmodifiable(result);
    } on Exception catch (error) {
      _dirty.addAll(dirty);
      throw TokenMetadataReadFailed(error);
    }
  }
}
