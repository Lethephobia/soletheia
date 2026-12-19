import 'dart:async';

import 'package:application/account.dart';
import 'package:application/program.dart';
import 'package:http/http.dart' as http;

import '../../json_rpc/json_rpc_account_data.dart';
import '../../json_rpc/json_rpc_account_watch.dart';
import '../../json_rpc/json_rpc_client.dart';
import '../../json_rpc/json_rpc_web_socket_client.dart';
import 'anchor_idl_account.dart';
import 'pmp_document_cache.dart';
import 'pmp_idl_document.dart';
import 'pmp_program_idl_reader_config.dart';
import 'pmp_record.dart';

class PmpProgramIdlWatch {
  PmpProgramIdlWatch(
    this.metadataAddressDeriver,
    this.client,
    JsonRpcWebSocketClient socket,
    http.Client httpClient,
    PmpProgramIdlReaderConfig config,
    this.programs,
  ) : watch = JsonRpcAccountWatch(socket, config.refreshInterval),
      documents = PmpDocumentCache(httpClient, config.httpTimeout);

  // The non-canonical publisher used by @solana/idl after the canonical PDA.
  static final _foundation = AccountAddress.fromBase58(
    'fndnu15PLXELbLsTqrfbiweBvsBj2o12RoVfkeCCbX2',
  );

  final MetadataAddressDeriver metadataAddressDeriver;
  final JsonRpcClient client;
  final Set<AccountAddress> programs;
  final JsonRpcAccountWatch<Map<AccountAddress, ProgramIdl?>> watch;
  final PmpDocumentCache documents;
  late final _addresses = Future.wait(programs.map(_deriveAddresses));
  final _accounts = <String, JsonRpcAccountData?>{};
  final _records = <String, PmpRecord?>{};
  final _results = <AccountAddress, ProgramIdl?>{};
  final _urls = <AccountAddress, Set<Uri>>{};

  Stream<Map<AccountAddress, ProgramIdl?>> get stream => watch.snapshots(_read);

  Future<Map<ProgramIdlSource, String>> _deriveAddresses(
    AccountAddress program,
  ) async {
    return {
      ProgramIdlSource.canonicalPmp:
          (await metadataAddressDeriver.derivePmpRecord(
            program,
            PmpSeed.idl,
          )).toBase58(),
      ProgramIdlSource.foundationPmp:
          (await metadataAddressDeriver.derivePmpRecord(
            program,
            PmpSeed.idl,
            authority: _foundation,
          )).toBase58(),
      ProgramIdlSource.legacyAnchor:
          (await metadataAddressDeriver.deriveAnchorIdl(program)).toBase58(),
    };
  }

  Future<Map<String, JsonRpcAccountData?>> _fetch(
    Iterable<String> addresses,
  ) async {
    return (await client.accounts.read(
      addresses,
      minContextSlot: watch.minContextSlot,
      commitment: JsonRpcAccountWatch.commitment,
    )).accounts;
  }

  Future<Map<AccountAddress, ProgramIdl?>> _read(Set<String>? changed) async {
    try {
      final addresses =
          Map<AccountAddress, Map<ProgramIdlSource, String>>.fromIterables(
            programs,
            await _addresses,
          );
      if (watch.isStopped) return const {};
      final roots = addresses.values
          .expand((sources) => sources.values)
          .toSet();
      if (!watch.hasSubscriptions) await watch.subscribe(roots);
      // Resolve a changed publication against fresh fallback candidates for the
      // same program, even if their notifications have not arrived yet.
      final updated = await _fetch(
        changed == null
            ? roots
            : {
                for (final candidates in addresses.values)
                  if (candidates.values.any(changed.contains))
                    ...candidates.values,
              },
      );
      _accounts.addAll(updated);
      for (final entry in addresses.entries) {
        for (final source in entry.value.entries) {
          if (source.key == ProgramIdlSource.legacyAnchor ||
              !updated.containsKey(source.value)) {
            continue;
          }
          _records[source.value] = PmpRecord.read(
            entry.key,
            PmpSeed.idl,
            updated[source.value],
            expectedAuthority: source.key == ProgramIdlSource.foundationPmp
                ? _foundation
                : null,
          );
        }
      }
      final external = _records.values
          .map((record) => record?.externalAddress)
          .nonNulls
          .toSet();
      final subscribed = {...roots, ...external};
      await watch.subscribe(subscribed);
      if (watch.isStopped) return const {};
      _accounts.removeWhere((key, _) => !subscribed.contains(key));
      final referenced = await _fetch(
        external.where(
          (key) =>
              !updated.containsKey(key) &&
              (changed == null ||
                  changed.contains(key) ||
                  !_accounts.containsKey(key)),
        ),
      );
      _accounts.addAll(referenced);
      final requests = <Uri, Future<String?>>{};
      for (final entry in addresses.entries) {
        if (watch.isStopped) return const {};
        if (changed != null &&
            !entry.value.values.any(
              (key) =>
                  updated.containsKey(key) ||
                  referenced.containsKey(_records[key]?.externalAddress) ||
                  updated.containsKey(_records[key]?.externalAddress),
            )) {
          continue;
        }
        final urls = <Uri>{};
        _urls[entry.key] = urls;
        _results[entry.key] = await _resolve(
          entry.key,
          entry.value,
          urls,
          requests,
        );
      }
      return Map.unmodifiable(_results);
    } on Exception catch (error) {
      throw ProgramIdlReadFailed(error);
    } finally {
      documents.retain(_urls.values.expand((urls) => urls).toSet());
    }
  }

  Future<ProgramIdl?> _resolve(
    AccountAddress program,
    Map<ProgramIdlSource, String> addresses,
    Set<Uri> urls,
    Map<Uri, Future<String?>> requests,
  ) async {
    Exception? failure;
    for (final candidate in addresses.entries) {
      if (watch.isStopped) return null;
      final account = _accounts[candidate.value];
      if (account == null) continue;
      try {
        final document = candidate.key == ProgramIdlSource.legacyAnchor
            ? AnchorIdlAccount.read(program, account)
            : await _readPmp(_records[candidate.value], urls, requests);
        if (document == null) continue;
        final idl = PmpIdlDocument.decode(
          program: program,
          address: account.address,
          source: candidate.key,
          authority: document.authority,
          text: document.text,
        );
        if (idl != null) return idl;
      } on FormatException {
        // A malformed publication must not hide a valid lower-priority IDL.
        continue;
      } on http.ClientException catch (error) {
        failure ??= error;
      } on TimeoutException catch (error) {
        failure ??= error;
      }
    }
    if (failure != null) throw failure;
    return null;
  }

  Future<({AccountAddress? authority, String text})?> _readPmp(
    PmpRecord? record,
    Set<Uri> urls,
    Map<Uri, Future<String?>> requests,
  ) async {
    if (record == null) return null;
    final String? text;
    if (record.documentUri case final uri?) {
      urls.add(uri);
      text = await requests.putIfAbsent(uri, () => documents.read(uri));
    } else {
      text = record.text(
        externalBytes: _accounts[record.externalAddress]?.bytes,
      );
    }
    if (text == null) return null;
    return (authority: record.authority, text: text);
  }
}
