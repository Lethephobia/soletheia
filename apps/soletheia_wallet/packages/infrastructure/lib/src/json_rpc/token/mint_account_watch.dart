import 'dart:async';

import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:collection/collection.dart';

import '../account_slot_subscription.dart';
import '../json_rpc_client.dart';
import '../json_rpc_subscription_event.dart';
import '../json_rpc_watch.dart';
import '../json_rpc_web_socket_client.dart';
import 'get_slot_leader.dart';
import 'json_rpc_mint_account_reader_config.dart';
import 'metadata_account.dart';
import 'simulate_metadata_emit.dart';
import 'token_account_rpc.dart';

class MintAccountWatch {
  MintAccountWatch(
    this.metadataAddressDeriver,
    this.client,
    this.socket,
    this.config,
    this.mints,
  );

  final MetadataAddressDeriver metadataAddressDeriver;
  final JsonRpcClient client;
  final JsonRpcWebSocketClient socket;
  final JsonRpcMintAccountReaderConfig config;
  final Set<MintAccountAddress> mints;
  late final _addresses = {
    for (final mint in mints) mint: mint.value.toBase58(),
  };
  late final _pdaFuture = Future.wait(
    mints.map(
      (mint) async =>
          (await metadataAddressDeriver.deriveMetaplexMetadata(mint))
              .toBase58(),
    ),
  );
  final _accounts = <String, MetadataAccount?>{};
  final _emitted = <MintAccountAddress, TokenMetadata?>{};
  final _editionAddresses = <MintAccountAddress, Future<String>>{};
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

  Stream<Map<MintAccountAddress, MintAccount>> get stream {
    final snapshots =
        JsonRpcWatch<Map<MintAccountAddress, MintAccount>>(
          refreshInterval: config.refreshInterval,
        ).watch<String, int>(
          events: _events.stream,
          onNotification: (address, slot) {
            _dirty.add(address);
            if (slot > _slot) _slot = slot;
          },
          read: _read,
        );
    Map<MintAccountAddress, MintAccount>? previous;
    const equality = MapEquality<MintAccountAddress, MintAccount>();
    return snapshots.transform(
      StreamTransformer.fromHandlers(
        handleData: (snapshot, sink) {
          if (equality.equals(previous, snapshot)) return;
          previous = snapshot;
          sink.add(snapshot);
        },
        handleError: (Object error, StackTrace stack, sink) {
          previous = null;
          sink.addError(error, stack);
        },
      ),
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
            address: AccountSlotSubscription.account(
              address,
              commitment: TokenAccountRpc.commitment,
            ),
        })
        .listen(_events.add, onError: _events.addError);
  }

  Future<void> _fetch(Iterable<String> addresses) async {
    if (_stopped) return;
    final snapshot = await client.accounts.read(
      addresses,
      minContextSlot: _slot,
      commitment: TokenAccountRpc.commitment,
    );
    for (final entry in snapshot.accounts.entries) {
      final raw = entry.value;
      _accounts[entry.key] = raw == null ? null : MetadataAccount(raw);
    }
  }

  Future<Map<MintAccountAddress, MintAccount>> _read({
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
      final mintAccounts = <MintAccountAddress, MintAccount>{};
      final metaplex =
          <
            MintAccountAddress,
            ({TokenMetadata metadata, bool? isNonFungible})
          >{};
      final editions = <MintAccountAddress, String>{};
      for (final mint in mints) {
        final baseMint = _accounts[_addresses[mint]]?.readMint();
        if (baseMint == null) continue;
        mintAccounts[mint] = baseMint;
        final pda = pdas[mint]!;
        final info = _accounts[pda]?.readMetaplex(
          mint,
          TokenMetadataSource.metaplex(
            address: AccountAddress.fromBase58(pda),
            owner: AccountAddress.fromBase58(MetadataAccount.metaplex),
          ),
        );
        if (info == null) continue;
        metaplex[mint] = info;
        if (info.isNonFungible == null &&
            baseMint.decimals.value == 0 &&
            baseMint.supply.value <= BigInt.one) {
          editions[mint] = await _editionAddresses.putIfAbsent(
            mint,
            () async => (await metadataAddressDeriver.deriveMetaplexMetadata(
              mint,
              edition: true,
            )).toBase58(),
          );
        }
      }
      final pointers = {
        for (final mint in mintAccounts.values)
          if (mint.extensionOf(MintExtensionType.metadataPointer)?.value
              case MintExtensionMetadataPointer(
                metadataAddress: final metadataAddress?,
              ))
            mint.address: metadataAddress.toBase58(),
      };
      final external = {
        ...pointers.values,
        ...editions.values,
      }.difference(base);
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
      final result = <MintAccountAddress, MintAccount>{};
      String? feePayer;
      for (final entry in mintAccounts.entries) {
        final mint = entry.key;
        final mintAddress = _addresses[mint]!;
        final pointer = pointers[mint];
        final target = _accounts[pointer];
        final pda = pdas[mint]!;
        TokenMetadata? metadata;
        if (pointer != null && target != null) {
          final source = TokenMetadataSource.metadataPointer(
            address: AccountAddress.fromBase58(pointer),
            owner: AccountAddress.fromBase58(target.owner),
          );
          if (target.owner == MetadataAccount.metaplex && pointer == pda) {
            metadata = metaplex[mint]?.metadata.copyWith(source: source);
          } else if (target.owner == TokenProgram.token2022.programId &&
              pointer == mintAddress) {
            if (entry.value.extensionOf(MintExtensionType.tokenMetadata)?.value
                case MintExtensionTokenMetadata(
                  :final name,
                  :final symbol,
                  :final uri,
                  :final updateAuthority,
                  :final additionalMetadata,
                )) {
              metadata = TokenMetadata(
                source: source,
                name: name,
                symbol: symbol,
                uri: uri,
                updateAuthority: updateAuthority,
                additionalMetadata: additionalMetadata,
              );
            }
          } else if (target.owner != MetadataAccount.metaplex &&
              target.owner != TokenProgram.token2022.programId) {
            if (refreshAll ||
                dirty.contains(pointer) ||
                dirty.contains(mintAddress) ||
                !_emitted.containsKey(mint)) {
              // A validator identity supplies the simulation's fee payer without
              // requiring a funded wallet or requesting a user signature.
              feePayer ??= (await client.call(const GetSlotLeader())).result;
              if (_stopped) break;
              final method = SimulateMetadataEmit(
                address: pointer,
                owner: target.owner,
                feePayer: feePayer,
                minContextSlot: _slot,
              );
              final bytes = await method.read(client);
              _emitted[mint] = bytes == null
                  ? null
                  : MetadataAccount.readEmitted(bytes, mint, source);
            }
            metadata = _emitted[mint];
          }
        }
        final info = metaplex[mint];
        result[mint] = entry.value.copyWith(
          metadata: metadata ?? info?.metadata,
          isMetaplexNft:
              info?.isNonFungible ??
              _accounts[editions[mint]]?.isMetaplexEdition ??
              false,
        );
      }
      return Map.unmodifiable(result);
    } on Exception catch (error) {
      _dirty.addAll(dirty);
      throw MintAccountReadFailed(error);
    }
  }
}
