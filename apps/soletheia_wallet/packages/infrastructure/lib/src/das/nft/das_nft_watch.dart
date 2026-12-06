import 'dart:async';

import 'package:application/account.dart';
import 'package:application/nft.dart';
import 'package:application/token.dart';
import 'package:collection/collection.dart';
import 'package:http/http.dart' as http;

import '../../json_rpc/json_rpc_client.dart';
import '../../json_rpc/json_rpc_exception.dart';
import 'das_nft_options.dart';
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
  static const _invalidParams = -32602;

  late final _controller = StreamController<List<Nft>>(
    onListen: _start,
    onCancel: _cancel,
  );
  StreamSubscription<List<TokenAccount>>? _accountSubscription;
  StreamSubscription<Map<MintAccountAddress, MintAccount>>? _mintSubscription;
  Set<MintAccountAddress>? _requested;
  Map<NftAssetId, Nft>? _indexed;
  Map<MintAccountAddress, TokenAccount> _held = {};
  Map<MintAccountAddress, MintAccount>? _native;
  Map<NftAssetId, Nft>? _previous;
  Timer? _timer;
  bool _dasUnsupported = false;
  var _options = DasNftOptions.full;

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
    final assets = <NftAssetId, Nft>{};
    try {
      for (var page = 1; ; page++) {
        final result = await _fetchPage(page);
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
    _held = {};
    for (final account in accounts) {
      if (account.owner == _owner && account.amount.value > BigInt.zero) {
        _held.putIfAbsent(account.mint, () => account);
      }
    }
    final next = {
      for (final account in _held.values)
        if (account.program == TokenProgram.token2022) account.mint,
    };
    if (const SetEquality<MintAccountAddress>().equals(next, _requested)) {
      _emit();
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
            _native = snapshot;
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

  Nft _fromMint(MintAccount mint, TokenAccount account) {
    final metadata = mint.metadata;
    return Nft(
      id: NftAssetId(mint.address.value),
      standard: NftStandard.token2022(mintAccount: mint, tokenAccount: account),
      ownership: _ownership(account, mint),
      name: metadata?.name,
      symbol: metadata?.symbol,
      uri: metadata?.uri,
      mutable: metadata == null
          ? null
          : metadata.isMutable ?? metadata.updateAuthority != null,
      burnt: false,
    );
  }

  NftOwnership _ownership(
    TokenAccount account,
    MintAccount? mint, [
    NftOwnership? indexed,
  ]) {
    return NftOwnership(
      owner: account.owner,
      ownershipModel: indexed?.ownershipModel ?? NftOwnershipModel.token,
      frozen: indexed?.frozen ?? account.frozen,
      nonTransferable:
          indexed?.nonTransferable ??
          (mint == null
              ? null
              : mint.extensionOf(MintExtensionType.nonTransferable) != null),
      delegated: indexed?.delegated ?? account.delegate != null,
      delegate: indexed?.delegated == false
          ? null
          : indexed?.delegate ?? account.delegate,
    );
  }

  Nft _enrich(Nft asset, Map<MintAccountAddress, MintAccount> mints) {
    final standard = asset.standard;
    if (standard is! TokenMetadataNftStandard) return asset;
    final address = asset.mintAddress;
    final account = _held[address];
    if (account == null) return asset;
    final mint = mints[address];
    return asset.copyWith(
      ownership: _ownership(account, mint, asset.ownership),
      standard: standard.copyWith(tokenAccount: account, mintAccount: mint),
      name: asset.name ?? mint?.metadata?.name,
      symbol: asset.symbol ?? mint?.metadata?.symbol,
      uri: asset.uri ?? mint?.metadata?.uri,
      mutable: asset.mutable ?? mint?.metadata?.isMutable,
    );
  }

  void _emit() {
    final indexed = _indexed;
    final native = _native;
    if (indexed == null || native == null) return;
    final assets = {
      for (final asset in indexed.values) asset.id: _enrich(asset, native),
    };
    for (final mint in native.values) {
      final account = _held[mint.address];
      if (account == null || !mint.isToken2022Nft) continue;
      assets.putIfAbsent(
        NftAssetId(mint.address.value),
        () => _fromMint(mint, account),
      );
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
    int page,
  ) async {
    try {
      final response = await _client.call(
        GetAssetsByOwner(
          _owner,
          page,
          options: _options,
        ),
      );
      return response.result;
    } on JsonRpcServerError catch (error) {
      // Keep collection metadata on endpoints that only reject newer options.
      final fallback = _options.fallback;
      if (error.code == _invalidParams &&
          fallback != null &&
          _controller.hasListener) {
        _options = fallback;
        return _fetchPage(page);
      }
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
