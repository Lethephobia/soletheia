import 'package:application/account.dart';
import 'package:application/program.dart';

import '../json_rpc_account_data.dart';
import '../json_rpc_account_watch.dart';
import '../json_rpc_client.dart';
import '../json_rpc_exception.dart';
import '../json_rpc_web_socket_client.dart';
import '../program/program_account_decoder.dart';
import 'account_decoder.dart';
import 'json_rpc_account_reader_config.dart';

class AccountWatch {
  AccountWatch(
    this.client,
    this.decoder,
    JsonRpcWebSocketClient socket,
    JsonRpcAccountReaderConfig config,
    Set<AccountAddress> addresses,
  ) : _roots = {for (final address in addresses) address.toBase58(): address},
      _watch = JsonRpcAccountWatch(socket, config.refreshInterval);

  final JsonRpcClient client;
  final AccountDecoder decoder;
  final Map<String, AccountAddress> _roots;
  final JsonRpcAccountWatch<Map<AccountAddress, Account?>> _watch;
  final _raw = <String, JsonRpcAccountData?>{};
  final _dependencies = <String, String>{};
  final _headers = <String, JsonRpcAccountData?>{};
  final _results = <AccountAddress, Account?>{};

  Stream<Map<AccountAddress, Account?>> get stream => _watch.snapshots(_read);

  Future<Map<AccountAddress, Account?>> _read(Set<String>? changed) async {
    try {
      final roots = _roots.keys.toSet();
      if (!_watch.hasSubscriptions) await _watch.subscribe(roots);
      final raw = await client.accounts.read(
        changed == null ? roots : roots.intersection(changed),
        commitment: JsonRpcAccountWatch.commitment,
        minContextSlot: _watch.minContextSlot,
      );
      if (_watch.isStopped) return const {};
      if (raw.slot > _watch.minContextSlot) _watch.minContextSlot = raw.slot;
      _raw.addAll(raw.accounts);
      for (final entry in raw.accounts.entries) {
        final info = entry.value;
        final related = info == null
            ? null
            : ProgramAccountDecoder.programDataAddress(info);
        if (related == null) {
          _dependencies.remove(entry.key);
        } else {
          _dependencies[entry.key] = related.toBase58();
        }
      }
      final related = _dependencies.values.toSet();
      await _watch.subscribe({...roots, ...related});
      if (_watch.isStopped) return const {};
      _headers.removeWhere((key, _) => !related.contains(key));
      final refreshedDependencies = raw.accounts.keys
          .map((root) => _dependencies[root])
          .nonNulls
          .toSet();
      final headers = await client.accounts.read(
        related.where(
          (key) =>
              changed == null ||
              changed.contains(key) ||
              !_headers.containsKey(key) ||
              refreshedDependencies.contains(key),
        ),
        minContextSlot: _watch.minContextSlot,
        commitment: JsonRpcAccountWatch.commitment,
        dataLength: ProgramAccountDecoder.programDataHeaderLength,
      );
      if (_watch.isStopped) return const {};
      _headers.addAll(headers.accounts);
      for (final entry in _roots.entries) {
        final dependency = _dependencies[entry.key];
        if (!raw.accounts.containsKey(entry.key) &&
            !headers.accounts.containsKey(dependency)) {
          continue;
        }
        final info = _raw[entry.key];
        ProgramData? programData;
        if (dependency != null && info != null) {
          final header = _headers[dependency];
          if (header == null ||
              header.owner != info.owner ||
              header.executable) {
            throw const JsonRpcInvalidResponse();
          }
          programData = ProgramAccountDecoder.readProgramData(
            header.address,
            header.bytes,
          );
        }
        _results[entry.value] = info == null
            ? null
            : await decoder.read(info, programData: programData);
      }
      return Map.unmodifiable(_results);
    } on Exception catch (error) {
      throw AccountReadFailed(error);
    }
  }
}
