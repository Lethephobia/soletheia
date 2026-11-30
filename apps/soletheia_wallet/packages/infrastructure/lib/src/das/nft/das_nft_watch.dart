import 'dart:async';

import 'package:application/account.dart';
import 'package:application/nft.dart';
import 'package:application/token.dart';
import 'package:collection/collection.dart';
import 'package:http/http.dart' as http;

import '../../json_rpc/json_rpc_client.dart';
import '../../json_rpc/json_rpc_exception.dart';
import 'das_nft_reader_config.dart';
import 'get_assets_by_owner.dart';

class DasNftWatch {
  DasNftWatch(
    this._client,
    this._accounts,
    this._mints,
    this._owner,
    this._config,
  );

  final JsonRpcClient _client;
  final TokenAccountReader _accounts;
  final MintAccountReader _mints;
  final AccountAddress _owner;
  final DasNftReaderConfig _config;
  static const _methodNotFound = -32601;

  late final _controller = StreamController<List<Nft>>(
    onListen: _start,
    onCancel: _cancel,
  );
  StreamSubscription<List<TokenAccount>>? _accountSubscription;
  StreamSubscription<Map<MintAccountAddress, MintAccount>>? _mintSubscription;
  Set<MintAccountAddress>? _requested;
  Map<NftAssetId, Nft>? _indexed;
  Map<NftAssetId, Nft>? _native;
  Map<NftAssetId, Nft>? _previous;
  Timer? _timer;
  bool _dasUnsupported = false;

  Stream<List<Nft>> get stream => _controller.stream;

  void _start() {
    _accountSubscription = _accounts
        .watchByOwner(_owner)
        .listen(
          _onAccounts,
          onError: (Object error, StackTrace stack) {
            _requested = null;
            unawaited(_mintSubscription?.cancel());
            _mintSubscription = null;
            _native = null;
            _report(error, stack);
          },
          onDone: () {
            _accountSubscription = null;
            _closeIfDone();
          },
        );
    unawaited(_refresh());
  }

  Future<void> _refresh() async {
    final address = _owner.toBase58();
    final assets = <NftAssetId, Nft>{};
    try {
      for (var page = 1; ; page++) {
        final result = await _fetchPage(address, page);
        if (!_controller.hasListener) return;
        for (final asset in result.assets) {
          assets[asset.id] = asset;
        }
        if (!result.hasMore) break;
      }
      _indexed = assets;
      _emit();
    } on NftReaderUnsupported {
      if (!_controller.hasListener) return;
      _dasUnsupported = true;
      _indexed = {};
      _emit();
      _closeIfDone();
      return;
    } on NftReaderException catch (error, stack) {
      if (!_controller.hasListener) return;
      _indexed = null;
      _report(error, stack);
    }
    _timer = Timer(_config.refreshInterval, _refresh);
  }

  void _onAccounts(List<TokenAccount> accounts) {
    final next = {
      for (final account in accounts)
        if (account.program == TokenProgram.token2022 &&
            account.amount.value > BigInt.zero)
          account.mint,
    };
    if (const SetEquality<MintAccountAddress>().equals(next, _requested)) {
      return;
    }
    _requested = next;
    unawaited(_mintSubscription?.cancel());
    _mintSubscription = null;
    if (next.isEmpty) {
      _native = {};
      _emit();
      return;
    }
    _native = null;
    _mintSubscription = _mints
        .watchMany(next)
        .listen(
          (snapshot) {
            if (!identical(next, _requested)) return;
            _native = {
              for (final asset
                  in snapshot.values
                      .where((mint) => mint.isToken2022Nft)
                      .map(_fromMint))
                asset.id: asset,
            };
            _emit();
          },
          onError: (Object error, StackTrace stack) {
            if (!identical(next, _requested)) return;
            _native = null;
            _report(error, stack);
          },
          onDone: () {
            if (!identical(next, _requested)) return;
            _mintSubscription = null;
            _closeIfDone();
          },
        );
  }

  static Nft _fromMint(MintAccount mint) {
    final metadata = mint.metadata;
    return Nft(
      id: NftAssetId(mint.address.value),
      standard: const NftStandard.token2022(),
      name: metadata?.name,
      symbol: metadata?.symbol,
      metadataUri: metadata?.uri,
    );
  }

  void _emit() {
    final indexed = _indexed;
    final native = _native;
    if (indexed == null || native == null) return;
    final assets = {...indexed};
    for (final entry in native.entries) {
      assets.putIfAbsent(entry.key, () => entry.value);
    }
    if (const MapEquality<NftAssetId, Nft>().equals(_previous, assets)) return;
    _previous = assets;
    _controller.add(List.unmodifiable(assets.values));
  }

  void _report(Object error, StackTrace stack) {
    _previous = null;
    _controller.addError(
      error is Exception && error is! NftReaderException
          ? NftReadFailed(error)
          : error,
      stack,
    );
  }

  void _closeIfDone() {
    if (_dasUnsupported &&
        _accountSubscription == null &&
        _mintSubscription == null) {
      unawaited(_controller.close());
    }
  }

  Future<void> _cancel() async {
    _timer?.cancel();
    _requested = null;
    await Future.wait([
      if (_accountSubscription case final subscription?) subscription.cancel(),
      if (_mintSubscription case final subscription?) subscription.cancel(),
    ]);
  }

  Future<({List<Nft> assets, bool hasMore})> _fetchPage(
    String address,
    int page,
  ) async {
    try {
      final response = await _client.call(GetAssetsByOwner(address, page));
      return response.result;
    } on JsonRpcServerError catch (error) {
      if (error.code == _methodNotFound) throw const NftReaderUnsupported();
      throw NftReadFailed(error);
    } on JsonRpcInvalidResponse {
      throw const InvalidNftReaderResponse();
    } on FormatException {
      throw const InvalidNftReaderResponse();
    } on JsonRpcHttpError catch (error) {
      throw NftReadFailed(error);
    } on http.ClientException catch (error) {
      throw NftReadFailed(error);
    } on TimeoutException catch (error) {
      throw NftReadFailed(error);
    }
  }
}
