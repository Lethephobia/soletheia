import 'dart:async';
import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/program.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:test/test.dart';

import '../../support/program_rpc_fixture.dart';

void main() {
  const loader = 'BPFLoaderUpgradeab1e11111111111111111111111';
  final program = AccountAddress(Uint8List(32)..first = 10);
  final data = AccountAddress(Uint8List(32)..first = 11);
  final authority = AccountAddress(Uint8List(32)..first = 12);
  final key = program.toBase58();
  late ProgramRpcFixture rpc;
  late ProgramAccountReader reader;

  Uint8List programData({AccountAddress? authority}) {
    final bytes = Uint8List(45)..first = 3;
    ByteData.sublistView(bytes).setUint64(4, 123456789, Endian.little);
    if (authority != null) {
      bytes[12] = 1;
      bytes.setAll(13, authority.bytes);
    }
    return bytes;
  }

  setUp(() {
    rpc = ProgramRpcFixture();
    reader = JsonRpcProgramAccountReader(
      client: rpc.client,
      webSocketClient: rpc,
    );
  });

  test(
    'watches creation, authority revocation, loader change, and removal',
    () async {
      final iterator = StreamIterator(reader.watchByAddress(program));
      addTearDown(iterator.cancel);
      Future<ProgramAccount?> next() async {
        expect(await iterator.moveNext(), isTrue);
        return iterator.current;
      }

      expect(await next(), isNull);
      expect(rpc.subscriptions, {key});
      rpc.setAccount(key, loader, [
        2,
        0,
        0,
        0,
        ...data.bytes,
      ], executable: true);
      rpc.setAccount(
        data.toBase58(),
        loader,
        programData(authority: authority),
      );
      rpc.notify(key, 12);
      final account = (await next())!;
      expect(account.address, program);
      expect(account.owner.toBase58(), loader);
      expect(account.executable, isTrue);
      expect(
        account.programData,
        ProgramData(
          programdataAddress: data,
          slot: 123456789,
          upgradeAuthorityAddress: authority,
        ),
      );
      expect(rpc.subscriptions, {key, data.toBase58()});
      expect(
        rpc.requests.last.params.last['minContextSlot'],
        greaterThanOrEqualTo(12),
      );
      expect(
        rpc.requests.every((r) => r.params.last['dataSlice']['length'] == 45),
        isTrue,
      );

      rpc.setAccount(data.toBase58(), loader, programData());
      rpc.notify(data.toBase58(), 23);
      expect((await next())!.programData!.upgradeAuthorityAddress, isNull);

      rpc.setAccount(
        key,
        'NativeLoader1111111111111111111111111111111',
        [],
        executable: true,
      );
      rpc.reconnect();
      expect((await next())!.programData, isNull);
      expect(rpc.subscriptions, {key});
      rpc.accounts.remove(key);
      rpc.notify(key, 30);
      expect(await next(), isNull);
      await iterator.cancel();
      expect(rpc.subscriptions, isEmpty);
    },
  );

  test('invalid or missing ProgramData is an error, and an identical recovery is emitted', () async {
    rpc.setAccount(key, loader, [2, 0, 0, 0, ...data.bytes], executable: true);
    rpc.setAccount(data.toBase58(), loader, programData());
    final events = reader
        .watchByAddress(program)
        .transform(
          StreamTransformer<ProgramAccount?, Object?>.fromHandlers(
            handleData: (value, sink) => sink.add(value),
            handleError: (Object error, StackTrace stack, sink) =>
                sink.add(error),
          ),
        );
    final iterator = StreamIterator(events);
    addTearDown(iterator.cancel);
    expect(await iterator.moveNext(), isTrue);
    final original = iterator.current;
    for (final invalid in [null, Uint8List(10), programData()..[12] = 2]) {
      if (invalid == null) {
        rpc.accounts.remove(data.toBase58());
      } else {
        rpc.setAccount(data.toBase58(), loader, invalid);
      }
      rpc.notify(data.toBase58(), 20);
      expect(await iterator.moveNext(), isTrue);
      expect(iterator.current, isA<ProgramAccountReadFailed>());
    }
    rpc.setAccount(data.toBase58(), loader, programData());
    rpc.reconnect();
    expect(await iterator.moveNext(), isTrue);
    expect(iterator.current, original);
  });
}
