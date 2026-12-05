import 'dart:math' as math;

import 'package:application/account.dart';
import 'package:application/program.dart';
import 'package:application/token.dart';

import '../json_rpc_account_data.dart';
import '../json_rpc_account_watch.dart';
import '../json_rpc_client.dart';
import '../json_rpc_exception.dart';
import '../json_rpc_web_socket_client.dart';
import '../program/get_program_data_header.dart';
import '../program/program_account_decoder.dart';
import '../token/get_slot_leader.dart';
import '../token/simulate_metadata_emit.dart';
import '../token/token_metadata_fields.dart';
import 'account_decoder.dart';
import 'get_account_info.dart';
import 'json_rpc_account_reader_config.dart';

class JsonRpcAccountReader implements AccountReader {
  const JsonRpcAccountReader({
    required this.client,
    required this.webSocketClient,
    this.config = const JsonRpcAccountReaderConfig(),
  });

  final JsonRpcClient client;
  final JsonRpcWebSocketClient webSocketClient;
  final JsonRpcAccountReaderConfig config;

  @override
  Stream<Account?> watchByAddress(AccountAddress address) {
    final watch = JsonRpcAccountWatch<Account?>(
      webSocketClient,
      config.refreshInterval,
    );
    final key = address.toBase58();
    ({int slot, JsonRpcAccountData? account})? snapshot;
    return watch.snapshots((changed) async {
      try {
        if (!watch.hasSubscriptions) await watch.subscribe({key});
        if (snapshot == null || changed == null || changed.contains(key)) {
          snapshot = (await client.call(
            GetAccountInfo(address, watch.minContextSlot),
          )).result;
        }
        final root = snapshot!;
        final info = root.account;
        final related = info == null
            ? null
            : ProgramAccountDecoder.programDataAddress(info);
        await watch.subscribe({key, if (related != null) related.toBase58()});
        if (info == null || watch.isStopped) return null;
        ProgramData? programData;
        if (related != null) {
          final header = (await client.call(
            GetProgramDataHeader(
              related.toBase58(),
              math.max(watch.minContextSlot, root.slot),
            ),
          )).result;
          if (header == null ||
              header.owner != info.owner ||
              header.executable) {
            throw const JsonRpcInvalidResponse();
          }
          programData = ProgramAccountDecoder.readProgramData(
            related,
            header.bytes,
          );
        }
        return await AccountDecoder.read(info, programData: programData);
      } on Exception catch (error) {
        throw AccountReadFailed(error);
      }
    });
  }

  @override
  Future<TokenMetadataAccount?> readExternalMetadata(
    OtherDataAccount account,
  ) async {
    try {
      final feePayer = (await client.call(const GetSlotLeader())).result;
      final bytes = await SimulateMetadataEmit(
        address: account.address.toBase58(),
        owner: account.owner.toBase58(),
        feePayer: feePayer,
      ).read(client);
      if (bytes == null) return null;
      final fields = TokenMetadataFields.readTokenMetadata(bytes);
      if (fields == null) return null;
      return TokenMetadataAccount(
        mint: fields.mint,
        metadata: fields.toMetadata(
          TokenMetadataSource.emit(
            address: account.address,
            owner: account.owner,
          ),
        ),
        lamports: account.lamports,
        data: account.data,
      );
    } on Exception catch (error) {
      throw AccountReadFailed(error);
    }
  }
}
