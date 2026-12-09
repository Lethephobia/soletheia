import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/program.dart';

import '../json_rpc_account_watch.dart';
import '../json_rpc_client.dart';
import 'elf_security_txt.dart';
import 'program_account_decoder.dart';

class JsonRpcProgramSecurityTxtReader implements ProgramSecurityTxtReader {
  JsonRpcProgramSecurityTxtReader(this.client);

  final JsonRpcClient client;
  static const _legacyLoaders = {
    'BPFLoader1111111111111111111111111111111111',
    'BPFLoader2111111111111111111111111111111111',
  };
  static const _cacheSize = 64;
  final _cache = <(AccountAddress, int), ProgramSecurityTxt?>{};

  @override
  Future<ProgramSecurityTxt?> read(DeployedProgramAccount program) async {
    final programData = program.programData;
    if (programData == null) {
      if (!_legacyLoaders.contains(program.owner.toBase58())) return null;
      return ElfSecurityTxt.read(program.data.bytes);
    }
    final address = programData.programdataAddress;
    final key = (address, programData.slot);
    if (_cache.containsKey(key)) return _cache[key];
    try {
      final encoded = address.toBase58();
      final snapshot = await client.accounts.read(
        [encoded],
        minContextSlot: programData.slot,
        commitment: JsonRpcAccountWatch.commitment,
      );
      final account = snapshot.accounts[encoded];
      if (account == null ||
          account.executable ||
          account.owner != program.owner) {
        return null;
      }
      final header = ProgramAccountDecoder.readProgramData(
        address,
        account.bytes,
      );
      if (header.slot != programData.slot ||
          account.bytes.length <
              ProgramAccountDecoder.programDataHeaderLength) {
        return null;
      }
      final record = ElfSecurityTxt.read(
        Uint8List.sublistView(
          account.bytes,
          ProgramAccountDecoder.programDataHeaderLength,
        ),
      );
      if (_cache.length >= _cacheSize) _cache.remove(_cache.keys.first);
      _cache[key] = record;
      return record;
    } on Exception catch (error) {
      throw ProgramSecurityTxtReadFailed(error);
    }
  }
}
