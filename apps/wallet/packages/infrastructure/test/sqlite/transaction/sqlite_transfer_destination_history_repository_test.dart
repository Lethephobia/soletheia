import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/network.dart';
import 'package:application/program.dart';
import 'package:application/transaction.dart';
import 'package:infrastructure/sqlite.dart';
import 'package:test/test.dart';

void main() {
  const mainnet = Cluster.mainnet;
  const devnet = Cluster.devnet;
  final source = AccountAddress(Uint8List(32));
  final other = AccountAddress(Uint8List(32)..last = 1);
  final destinations = [
    for (var i = 2; i < 8; i++) AccountAddress(Uint8List(32)..last = i),
  ];
  late Directory directory;
  late WalletDatabase database;
  late TransferDestinationHistoryRepository history;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('transfer-history');
    addTearDown(() => directory.delete(recursive: true));
    database = WalletDatabase(directory: directory);
    addTearDown(() => database.close());
    history = SqliteTransferDestinationHistoryRepository(database);
  });

  test('watches additions, repeat transfers and removals in order', () async {
    final updates = StreamIterator(
      history.watchRecent(mainnet, source: source),
    );
    addTearDown(updates.cancel);
    final first = destinations.first;
    final last = destinations.last;
    expect(await updates.moveNext(), isTrue);
    expect(updates.current, isEmpty);
    await history.record(mainnet, source: source, destination: first);
    expect(await updates.moveNext(), isTrue);
    expect(updates.current, [first]);
    final original = await database
        .recentTransferDestinations(mainnet.name, source.bytes)
        .getSingle();
    expect(original.id, hasLength(16));
    expect(original.id[6] >> 4, 4);
    await history.record(mainnet, source: source, destination: last);
    expect(await updates.moveNext(), isTrue);
    expect(updates.current, [last, first]);
    await history.record(mainnet, source: source, destination: first);
    expect(await updates.moveNext(), isTrue);
    expect(updates.current, [first, last]);
    await history.remove(mainnet, source: source, destination: last);
    expect(await updates.moveNext(), isTrue);
    expect(updates.current, [first]);
    final remaining = await database
        .recentTransferDestinations(mainnet.name, source.bytes)
        .getSingle();
    expect(remaining.id, original.id);
  });

  test(
    'keeps five destinations per source and cluster across restarts',
    () async {
      final first = destinations.first;
      await history.record(devnet, source: source, destination: first);
      await history.record(mainnet, source: other, destination: first);
      for (final address in destinations) {
        await history.record(mainnet, source: source, destination: address);
      }
      await history.record(mainnet, source: source, destination: source);
      await database.close();
      database = WalletDatabase(directory: directory);
      history = SqliteTransferDestinationHistoryRepository(database);
      expect(
        await history.watchRecent(mainnet, source: source).first,
        destinations.reversed.take(5),
      );
      expect(await history.watchRecent(mainnet, source: other).first, [first]);
      expect(await history.watchRecent(devnet, source: source).first, [first]);
      await history.remove(devnet, source: source, destination: first);
      expect(await history.watchRecent(devnet, source: source).first, isEmpty);
      expect(await history.watchRecent(mainnet, source: other).first, [first]);
    },
  );

  test('rolls back the new destination when pruning fails', () async {
    for (final address in destinations.take(5)) {
      await history.record(mainnet, source: source, destination: address);
    }
    await database.customStatement('''
      CREATE TRIGGER reject_prune BEFORE DELETE ON transfer_destination_history
      BEGIN SELECT RAISE(ABORT, 'cannot prune'); END
    ''');
    await expectLater(
      history.record(mainnet, source: source, destination: destinations.last),
      throwsA(isA<TransferDestinationHistoryRecordFailed>()),
    );
    expect(
      await history.watchRecent(mainnet, source: source).first,
      destinations.reversed.skip(1),
    );
    await expectLater(
      history.remove(mainnet, source: source, destination: destinations.first),
      throwsA(isA<TransferDestinationHistoryRemoveFailed>()),
    );
  });

  test('upgrades version 3 without losing IDL history', () async {
    const search = ProgramIdlSearch.query('Transfer');
    await SqliteProgramIdlSearchHistoryRepository(database)
        .record(mainnet, source, search);
    await database.customStatement('DROP TABLE transfer_destination_history');
    await database.customStatement('PRAGMA user_version = 3');
    await database.close();
    database = WalletDatabase(directory: directory);
    history = SqliteTransferDestinationHistoryRepository(database);
    expect(await history.watchRecent(mainnet, source: source).first, isEmpty);
    await history.record(mainnet, source: source, destination: other);
    expect(await history.watchRecent(mainnet, source: source).first, [other]);
    final searches = SqliteProgramIdlSearchHistoryRepository(database);
    expect(await searches.watchRecent(mainnet, source).first, [search]);
  });
}
