import 'dart:async';

import 'package:infrastructure/src/json_rpc/json_rpc_account_watch.dart';
import 'package:test/test.dart';

import '../support/account_rpc_fixture.dart';

void main() {
  test('an old subscription can advance the slot and trigger a full read during handover', () async {
    final socket = AccountRpcFixture();
    final watch = JsonRpcAccountWatch<int>(socket, const Duration(days: 1));
    final changes = <Set<String>?>[];
    final stream = watch.snapshots((changed) async {
      changes.add(changed);
      return watch.minContextSlot;
    });
    final snapshots = StreamIterator(stream);
    addTearDown(snapshots.cancel);
    await watch.subscribe({'old'});
    final notify = socket.notify;
    expect(await snapshots.moveNext(), isTrue);
    await watch.subscribe({'new'});
    notify('old', 150);
    notify('old', 130);
    socket.notify('new', 120);
    expect(await snapshots.moveNext(), isTrue);
    expect(snapshots.current, 150);
    expect(changes, [null, null]);
    socket.reconnect();
    await Future<void>.delayed(Duration.zero);
    expect(socket.subscriptions, {'new'});
  });
}
