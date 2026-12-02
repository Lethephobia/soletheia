import 'dart:math' as math;
import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/program.dart';

import '../json_rpc_account_watch.dart';
import '../json_rpc_client.dart';
import '../json_rpc_exception.dart';
import '../json_rpc_web_socket_client.dart';
import 'get_program_account_header.dart';
import 'json_rpc_program_account_reader_config.dart';

class JsonRpcProgramAccountReader implements ProgramAccountReader {
  const JsonRpcProgramAccountReader({
    required this.client,
    required this.webSocketClient,
    this.config = const JsonRpcProgramAccountReaderConfig(),
  });

  final JsonRpcClient client;
  final JsonRpcWebSocketClient webSocketClient;
  final JsonRpcProgramAccountReaderConfig config;
  static const _upgradeableLoader =
      'BPFLoaderUpgradeab1e11111111111111111111111';

  @override
  Stream<ProgramAccount?> watchByAddress(AccountAddress address) {
    final watch = JsonRpcAccountWatch<ProgramAccount?>(
      webSocketClient,
      config.refreshInterval,
    );
    final program = address.toBase58();
    return watch.snapshots((_) async {
      try {
        if (!watch.hasSubscriptions) await watch.subscribe({program});
        final header = (await client.call(
          GetProgramAccountHeader(program, watch.minContextSlot),
        )).result;
        ProgramData? programData;
        if (header != null &&
            header.executable &&
            header.owner.toBase58() == _upgradeableLoader) {
          final bytes = header.bytes;
          if (bytes.length < 36 ||
              ByteData.sublistView(bytes).getUint32(0, Endian.little) != 2) {
            throw const JsonRpcInvalidResponse();
          }
          final dataAddress = AccountAddress(
            Uint8List.sublistView(bytes, 4, 36),
          );
          final key = dataAddress.toBase58();
          await watch.subscribe({program, key});
          if (watch.isStopped) return null;
          final data = (await client.call(
            GetProgramAccountHeader(
              key,
              math.max(watch.minContextSlot, header.contextSlot),
            ),
          )).result;
          if (data == null || data.owner != header.owner || data.executable) {
            throw const JsonRpcInvalidResponse();
          }
          programData = _decodeProgramData(dataAddress, data.bytes);
        } else {
          await watch.subscribe({program});
        }
        if (header == null) return null;
        return ProgramAccount(
          address: address,
          owner: header.owner,
          executable: header.executable,
          programData: programData,
        );
      } on Exception catch (error) {
        throw ProgramAccountReadFailed(error);
      }
    });
  }

  static ProgramData _decodeProgramData(
    AccountAddress address,
    Uint8List bytes,
  ) {
    if (bytes.length < 13) throw const JsonRpcInvalidResponse();
    final data = ByteData.sublistView(bytes);
    if (data.getUint32(0, Endian.little) != 3) {
      throw const JsonRpcInvalidResponse();
    }
    final authority = switch (bytes[12]) {
      0 => null,
      1 when bytes.length >= 45 => AccountAddress(
        Uint8List.sublistView(bytes, 13, 45),
      ),
      _ => throw const JsonRpcInvalidResponse(),
    };
    return ProgramData(
      programdataAddress: address,
      slot: data.getUint64(4, Endian.little),
      upgradeAuthorityAddress: authority,
    );
  }
}
