import 'dart:convert';
import 'dart:typed_data';

import 'package:application/application.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:infrastructure/rust.dart';
import 'package:test/test.dart';

import '../../support/account_rpc_fixture.dart';

void main() {
  setUpAll(initializeRust);
  tearDownAll(RustLib.dispose);

  const upgradeable = 'BPFLoaderUpgradeab1e11111111111111111111111';
  const legacy = 'BPFLoader2111111111111111111111111111111111';
  final address = AccountAddress(Uint8List(32)..last = 1);
  final programData = AccountAddress(Uint8List(32)..last = 2);
  final elf = Uint8List.fromList([
    0x7f,
    0x45,
    0x4c,
    0x46,
    0xff,
    ...utf8.encode(
      '=======BEGIN SECURITY.TXT V1=======\x00name\x00Example\x00description\x00Example description\x00=======END SECURITY.TXT V1=======',
    ),
  ]);
  final expected = ProgramSecurityTxt(
    name: ProgramName('Example'),
    description: ProgramDescription('Example description'),
  );

  DeployedProgramAccount deployed(int slot) {
    return DeployedProgramAccount(
      address: address,
      owner: AccountAddress.fromBase58(upgradeable),
      lamports: Lamports(BigInt.one),
      data: AccountData(Uint8List(36)),
      programData: ProgramData(programdataAddress: programData, slot: slot),
    );
  }

  test('reads the embedded program text once per deployment, including missing records', () async {
    final rpc = AccountRpcFixture();
    final reader = JsonRpcProgramSecurityTxtReader(rpc.client);
    final header = Uint8List(45)..first = 3;
    ByteData.sublistView(header).setUint64(4, 20, Endian.little);
    rpc.setAccount(programData.toBase58(), upgradeable, [...header, ...elf]);
    expect(await reader.read(deployed(20)), expected);
    expect(await reader.read(deployed(20)), expected);
    expect(rpc.requests, hasLength(1));
    ByteData.sublistView(header).setUint64(4, 25, Endian.little);
    rpc.setAccount(programData.toBase58(), upgradeable, [
      ...header,
      ...elf.take(8),
    ]);
    expect(await reader.read(deployed(25)), isNull);
    expect(await reader.read(deployed(25)), isNull);
    expect(rpc.requests, hasLength(2));
  });

  test(
    'combines concurrent deployment reads and uses the highest requested slot',
    () async {
      final rpc = AccountRpcFixture();
      final reader = JsonRpcProgramSecurityTxtReader(rpc.client);
      final first = deployed(20);
      final secondData = AccountAddress(Uint8List(32)..last = 3);
      final second = first.copyWith(
        programData: first.programData!.copyWith(
          programdataAddress: secondData,
          slot: 21,
        ),
      );
      for (final program in [first, second]) {
        final data = program.programData!;
        final header = Uint8List(45)..first = 3;
        ByteData.sublistView(header).setUint64(4, data.slot, Endian.little);
        rpc.setAccount(data.programdataAddress.toBase58(), upgradeable, [
          ...header,
          ...elf,
        ]);
      }
      expect(
        await Future.wait([
          reader.read(first),
          reader.read(second),
          reader.read(first),
        ]),
        [expected, expected, expected],
      );
      expect(rpc.requests.single.params.first, [
        programData.toBase58(),
        secondData.toBase58(),
      ]);
      expect(rpc.requests.single.params.last['minContextSlot'], 21);
    },
  );

  test(
    'reads a legacy ELF locally, ignoring malformed or unframed records',
    () async {
      final rpc = AccountRpcFixture();
      final reader = JsonRpcProgramSecurityTxtReader(rpc.client);
      final program = DeployedProgramAccount(
        address: address,
        owner: AccountAddress.fromBase58(legacy),
        lamports: Lamports(BigInt.one),
        data: AccountData(elf),
      );
      expect(await reader.read(program), expected);
      expect(
        await reader.read(program.copyWith(data: AccountData(elf.sublist(4)))),
        isNull,
      );
      expect(
        await reader.read(
          program.copyWith(data: AccountData(elf.sublist(0, elf.length - 1))),
        ),
        isNull,
      );
      expect(rpc.requests, isEmpty);
    },
  );
}
