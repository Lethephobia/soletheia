import 'dart:io';
import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/network.dart';
import 'package:application/program.dart';
import 'package:infrastructure/sqlite.dart';
import 'package:test/test.dart';

void main() {
  final first = AccountAddress(Uint8List(32));
  final second = AccountAddress(Uint8List(32)..last = 1);
  const main = Cluster.mainnet;
  const dev = Cluster.devnet;
  const query = ProgramIdlSearch.query('Mint');
  const account = ProgramIdlSearch.entry(
    ProgramIdlCategory.accounts,
    ProgramIdlEntryId('Mint'),
  );
  const type = ProgramIdlSearch.entry(
    ProgramIdlCategory.types,
    ProgramIdlEntryId('Mint'),
  );
  late Directory directory;
  late WalletDatabase database;
  late SqliteProgramIdlSearchHistoryRepository history;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('idl-history');
    addTearDown(() => directory.delete(recursive: true));
    database = WalletDatabase(directory: directory);
    addTearDown(() => database.close());
    history = SqliteProgramIdlSearchHistoryRepository(database);
  });

  test('keeps the 16-byte v4 UUID when moving a search to the front', () async {
    await history.record(main, first, query);
    final original = await database
        .recentIdlSearches(main.name, first.bytes)
        .getSingle();
    expect(original.id, hasLength(16));
    expect(original.id[6] >> 4, 4);
    expect(original.id[8] >> 6, 2);

    await history.record(main, first, type);
    await history.record(main, first, query);
    final rows = await database.recentIdlSearches(main.name, first.bytes).get();
    expect(rows, hasLength(2));
    expect(rows.first.id, original.id);
    expect(rows.last.id, isNot(original.id));
  });

  test(
    'upgrades integer keys without changing history order or scope',
    () async {
      await database.customStatement('DROP TABLE transfer_destination_history');
      await database.customStatement('DROP TABLE program_idl_search_history');
      await database.customStatement('''
      CREATE TABLE program_idl_search_history (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        cluster TEXT NOT NULL,
        program BLOB NOT NULL,
        kind TEXT NOT NULL,
        value TEXT NOT NULL,
        UNIQUE (cluster, program, kind, value)
      )
    ''');
      for (final (cluster, kind) in [
        (main, 'query'),
        (dev, 'types'),
        (main, 'accounts'),
      ]) {
        await database.customStatement(
          'INSERT INTO program_idl_search_history (cluster, program, kind, value) '
          'VALUES (?, ?, ?, ?)',
          [cluster.name, first.bytes, kind, 'Mint'],
        );
      }
      await database.customStatement('PRAGMA user_version = 2');
      await database.close();
      database = WalletDatabase(directory: directory);
      history = SqliteProgramIdlSearchHistoryRepository(database);

      expect(await history.watchRecent(main, first).first, [account, query]);
      expect(await history.watchRecent(dev, first).first, [type]);
      final rows = await database
          .recentIdlSearches(main.name, first.bytes)
          .get();
      for (final row in rows) {
        expect(row.id, hasLength(16));
        expect(row.id[6] >> 4, 4);
      }
    },
  );

  test(
    'moves a repeat to the front and restores typed searches on reopen',
    () async {
      for (final search in [query, type, account, query]) {
        await history.record(main, first, search);
      }
      await database.close();
      database = WalletDatabase(directory: directory);
      history = SqliteProgramIdlSearchHistoryRepository(database);
      expect(await history.watchRecent(main, first).first, [
        query,
        account,
        type,
      ]);
      await history.remove(main, first, account);
      expect(await history.watchRecent(main, first).first, [query, type]);
    },
  );

  test(
    'round-trips typed entries and keeps instruction paths distinct',
    () async {
      const entries = [
        ProgramIdlSearch.entry(
          ProgramIdlCategory.instructions,
          ProgramIdlEntryId('write'),
        ),
        ProgramIdlSearch.entry(
          ProgramIdlCategory.instructions,
          ProgramIdlEntryId('a/b/write'),
        ),
        ProgramIdlSearch.entry(
          ProgramIdlCategory.instructions,
          ProgramIdlEntryId('a.b/write'),
        ),
        ProgramIdlSearch.entry(
          ProgramIdlCategory.events,
          ProgramIdlEntryId('write'),
        ),
        ProgramIdlSearch.entry(
          ProgramIdlCategory.errors,
          ProgramIdlEntryId('6000'),
        ),
      ];
      for (final entry in entries) {
        await history.record(main, first, entry);
      }
      expect(await history.watchRecent(main, first).first, entries.reversed);
      await history.remove(main, first, entries[1]);
      expect(await history.watchRecent(main, first).first, [
        entries[4],
        entries[3],
        entries[2],
        entries[0],
      ]);
    },
  );

  test('prunes and removes only within one program on one cluster', () async {
    await history.record(main, second, query);
    await history.record(dev, first, query);
    await history.record(main, first, query);
    for (var i = 0; i < 11; i++) {
      await history.record(main, first, ProgramIdlSearch.query('search $i'));
    }
    expect(await history.watchRecent(main, first).first, [
      for (var i = 10; i >= 1; i--) ProgramIdlSearch.query('search $i'),
    ]);
    await history.remove(dev, first, query);
    expect(await history.watchRecent(dev, first).first, isEmpty);
    expect(await history.watchRecent(main, second).first, [query]);
    expect(await history.watchRecent(main, first).first, hasLength(10));
  });

  test('adds the history table to version 1 without losing settings', () async {
    final endpoint = RpcEndpoint(Uri.https('rpc.example', '/custom'));
    await SqliteNetworkRepository(database).saveEndpoint(dev, endpoint);
    await database.customStatement('DROP TABLE transfer_destination_history');
    await database.customStatement('DROP TABLE program_idl_search_history');
    await database.customStatement('PRAGMA user_version = 1');
    await database.close();
    database = WalletDatabase(directory: directory);
    history = SqliteProgramIdlSearchHistoryRepository(database);
    await history.record(dev, first, account);
    expect(await history.watchRecent(dev, first).first, [account]);
    final endpoints = await SqliteNetworkRepository(database)
        .watchEndpoints()
        .first;
    expect(endpoints[dev], endpoint);
  });
}
