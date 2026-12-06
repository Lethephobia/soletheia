import 'dart:async';

import 'package:application/account.dart';
import 'package:application/program.dart';
import 'package:http/http.dart' as http;

import '../../json_rpc/get_multiple_accounts.dart';
import '../../json_rpc/json_rpc_account_data.dart';
import '../../json_rpc/json_rpc_account_watch.dart';
import '../../json_rpc/json_rpc_client.dart';
import '../../json_rpc/json_rpc_web_socket_client.dart';
import 'anchor_idl_account.dart';
import 'pmp_document_cache.dart';
import 'pmp_idl_document.dart';
import 'pmp_program_idl_reader_config.dart';
import 'pmp_record.dart';
import 'pmp_seed.dart';

class PmpProgramIdlWatch {
  PmpProgramIdlWatch(
    this.client,
    JsonRpcWebSocketClient socket,
    http.Client httpClient,
    PmpProgramIdlReaderConfig config,
    this.program,
  ) : watch = JsonRpcAccountWatch(socket, config.refreshInterval),
      documents = PmpDocumentCache(httpClient, config.httpTimeout);

  // The non-canonical publisher used by @solana/idl after the canonical PDA.
  static final _foundation = AccountAddress.fromBase58(
    'fndnu15PLXELbLsTqrfbiweBvsBj2o12RoVfkeCCbX2',
  );

  final JsonRpcClient client;
  final AccountAddress program;
  final JsonRpcAccountWatch<ProgramIdl?> watch;
  final PmpDocumentCache documents;
  late final _addresses = _deriveAddresses();

  Stream<ProgramIdl?> get stream => watch.snapshots(_read);

  Future<Map<ProgramIdlSource, String>> _deriveAddresses() async {
    return {
      ProgramIdlSource.canonicalPmp: await PmpRecord.address(
        program,
        PmpSeed.idl,
      ),
      ProgramIdlSource.foundationPmp: await PmpRecord.address(
        program,
        PmpSeed.idl,
        authority: _foundation,
      ),
      ProgramIdlSource.legacyAnchor: await AnchorIdlAccount.address(program),
    };
  }

  Future<Map<String, JsonRpcAccountData?>> _fetch(
    List<String> addresses,
  ) async {
    final response = await client.call(
      GetMultipleAccounts(
        addresses,
        watch.minContextSlot,
        commitment: JsonRpcAccountWatch.commitment,
      ),
    );
    return response.result;
  }

  Future<ProgramIdl?> _read(Set<String>? _) async {
    final urls = <Uri>{};
    try {
      final addresses = await _addresses;
      if (watch.isStopped) return null;
      if (!watch.hasSubscriptions) {
        await watch.subscribe(addresses.values.toSet());
      }
      final accounts = await _fetch(addresses.values.toList());
      final records = {
        for (final entry in addresses.entries)
          if (entry.key != ProgramIdlSource.legacyAnchor)
            entry.key: PmpRecord.read(
              program,
              PmpSeed.idl,
              accounts[entry.value],
              expectedAuthority: entry.key == ProgramIdlSource.foundationPmp
                  ? _foundation
                  : null,
            ),
      };
      // Subscribe to the complete set at once. Changing subscriptions sends a
      // ready event, so adding the two records one at a time can loop forever.
      final external = records.values
          .map((record) => record?.externalAddress)
          .nonNulls
          .toSet();
      await watch.subscribe({...addresses.values, ...external});
      if (watch.isStopped) return null;
      final referenced = external.isEmpty
          ? const <String, JsonRpcAccountData?>{}
          : await _fetch(external.toList());

      Exception? failure;
      for (final candidate in addresses.entries) {
        if (watch.isStopped) return null;
        final account = accounts[candidate.value];
        if (account == null) continue;
        try {
          final document = candidate.key == ProgramIdlSource.legacyAnchor
              ? AnchorIdlAccount.read(program, account)
              : await _readPmp(records[candidate.key], referenced, urls);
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
    } on Exception catch (error) {
      throw ProgramIdlReadFailed(error);
    } finally {
      documents.retain(urls);
    }
  }

  Future<({AccountAddress? authority, String text})?> _readPmp(
    PmpRecord? record,
    Map<String, JsonRpcAccountData?> referenced,
    Set<Uri> urls,
  ) async {
    if (record == null) return null;
    final String? text;
    if (record.documentUri case final uri?) {
      urls.add(uri);
      text = await documents.read(uri);
    } else {
      text = record.text(
        externalBytes: referenced[record.externalAddress]?.bytes,
      );
    }
    if (text == null) return null;
    return (authority: record.authority, text: text);
  }
}
