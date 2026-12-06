import 'dart:async';

import 'package:application/account.dart';
import 'package:application/program.dart';
import 'package:collection/collection.dart';
import 'package:http/http.dart' as http;

import '../../json_rpc/get_multiple_accounts.dart';
import '../../json_rpc/json_rpc_account_data.dart';
import '../../json_rpc/json_rpc_account_watch.dart';
import '../../json_rpc/json_rpc_client.dart';
import '../../json_rpc/json_rpc_web_socket_client.dart';
import 'pmp_document_cache.dart';
import 'pmp_program_metadata_reader_config.dart';
import 'pmp_record.dart';
import 'pmp_security_document.dart';
import 'pmp_seed.dart';

class PmpProgramMetadataWatch {
  PmpProgramMetadataWatch(
    this.client,
    JsonRpcWebSocketClient socket,
    http.Client httpClient,
    PmpProgramMetadataReaderConfig config,
    this.programs,
  ) : watch = JsonRpcAccountWatch(socket, config.refreshInterval),
      documents = PmpDocumentCache(httpClient, config.httpTimeout);

  final JsonRpcClient client;
  final Set<AccountAddress> programs;
  final JsonRpcAccountWatch<Map<AccountAddress, ProgramMetadata>> watch;
  final PmpDocumentCache documents;
  late final _pdas = Future.wait(
    programs.map((program) => PmpRecord.address(program, PmpSeed.security)),
  );
  final _records = <String, PmpRecord>{};
  final _accounts = <String, JsonRpcAccountData?>{};
  final _results = <AccountAddress, ProgramMetadata>{};
  final _urls = <AccountAddress, Uri>{};

  Stream<Map<AccountAddress, ProgramMetadata>> get stream =>
      watch.snapshots(_read);

  Future<Map<String, JsonRpcAccountData?>> _fetch(
    Iterable<String> addresses,
  ) async {
    final result = <String, JsonRpcAccountData?>{};
    for (final chunk in addresses.slices(GetMultipleAccounts.maxAddresses)) {
      if (watch.isStopped) break;
      final response = await client.call(
        GetMultipleAccounts(
          chunk,
          watch.minContextSlot,
          commitment: JsonRpcAccountWatch.commitment,
        ),
      );
      result.addAll(response.result);
    }
    return result;
  }

  Future<Map<AccountAddress, ProgramMetadata>> _read(
    Set<String>? changed,
  ) async {
    try {
      final pdas = Map<AccountAddress, String>.fromIterables(
        programs,
        await _pdas,
      );
      final base = pdas.values.toSet();
      if (watch.isStopped) return const {};
      if (!watch.hasSubscriptions) await watch.subscribe(base);
      final raw = await _fetch(
        changed == null ? base : base.intersection(changed),
      );
      for (final entry in pdas.entries) {
        if (!raw.containsKey(entry.value)) continue;
        final record = PmpRecord.read(
          entry.key,
          PmpSeed.security,
          raw[entry.value],
        );
        if (record == null) {
          _records.remove(entry.value);
        } else {
          _records[entry.value] = record;
        }
      }
      final external = _records.values
          .map((record) => record.externalAddress)
          .nonNulls
          .toSet();
      await watch.subscribe({...base, ...external});
      _accounts.removeWhere((address, _) => !external.contains(address));
      _accounts.addAll(
        await _fetch(
          external.where(
            (key) =>
                changed == null ||
                changed.contains(key) ||
                !_accounts.containsKey(key),
          ),
        ),
      );
      final requests = <Uri, Future<String?>>{};
      for (final entry in pdas.entries) {
        if (watch.isStopped) break;
        final record = _records[entry.value];
        if (changed != null &&
            !changed.contains(entry.value) &&
            !changed.contains(record?.externalAddress)) {
          continue;
        }
        _urls.remove(entry.key);
        _results.remove(entry.key);
        if (record == null) continue;
        try {
          final uri = record.documentUri;
          final String? text;
          if (uri == null) {
            text = record.text(
              externalBytes: _accounts[record.externalAddress]?.bytes,
            );
          } else {
            _urls[entry.key] = uri;
            try {
              text = await requests.putIfAbsent(uri, () => documents.read(uri));
            } on http.ClientException {
              continue;
            } on TimeoutException {
              continue;
            }
          }
          if (text == null) continue;
          final metadata = PmpSecurityDocument.decode(
            record,
            entry.value,
            text,
          );
          if (metadata != null) _results[entry.key] = metadata;
        } on FormatException {
          // An invalid publisher document does not hide other programs.
          continue;
        }
      }
      documents.retain(_urls.values.toSet());
      return Map.unmodifiable(_results);
    } on Exception catch (error) {
      throw ProgramMetadataReadFailed(error);
    }
  }
}
