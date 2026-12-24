import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:application/network.dart';
import 'package:application/transaction.dart';
import 'package:fake_async/fake_async.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:test/test.dart';

import '../../support/test_json_deserializer.dart';

class _Socket extends JsonRpcWebSocketClient {
  _Socket(this.signature)
    : super(
        Uri.parse('ws://localhost'),
        deserializer: const TestJsonDeserializer(),
      );

  final TransactionSignature signature;
  late void Function(TransactionConfirmationStatus, {Object? err}) notify;
  late void Function() disconnect;
  late void Function() reconnect;
  bool cancelled = false;

  @override
  Stream<JsonRpcSubscriptionEvent<K, T>> subscribe<K extends Object, T>(
    Map<K, JsonRpcSubscription<T>> requests,
  ) {
    expect(
      requests.keys,
      unorderedEquals([
        TransactionConfirmationStatus.confirmed,
        TransactionConfirmationStatus.finalized,
      ]),
    );
    for (final entry in requests.entries) {
      expect(entry.value.method, 'signatureSubscribe');
      expect(entry.value.params, [
        signature.toBase58(),
        {'commitment': (entry.key as TransactionConfirmationStatus).name},
      ]);
    }
    final events = StreamController<JsonRpcSubscriptionEvent<K, T>>(
      onCancel: () => cancelled = true,
    );
    notify = (status, {err}) {
      final result = requests[status]!.decodeNotification({
        'context': {'slot': 90},
        'value': {'err': err},
      });
      events.add(JsonRpcNotification(status as K, result));
    };
    disconnect = () => events.addError(const JsonRpcInvalidResponse());
    reconnect = () => events.add(JsonRpcSubscriptionsReady<K, T>());
    return events.stream;
  }
}

void main() {
  final signature = TransactionSignature(Uint8List(64)..last = 1);
  late _Socket socket;
  late TransactionConfirmationReader reader;
  late List<Object?> statuses;
  late Map<String, Object?> status;
  late int calls;
  Completer<void>? pending;

  setUp(() {
    calls = 0;
    pending = null;
    socket = _Socket(signature);
    status = {'slot': 42, 'err': null, 'confirmationStatus': 'confirmed'};
    statuses = [status];
    final client = MockClient((request) async {
      calls++;
      await pending?.future;
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['method'], 'getSignatureStatuses');
      expect(body['params'], [
        [signature.toBase58()],
        {'searchTransactionHistory': true},
      ]);
      return http.Response(
        jsonEncode({
          'jsonrpc': '2.0',
          'id': body['id'],
          'result': {
            'context': {'slot': 90},
            'value': statuses,
          },
        }),
        200,
      );
    });
    addTearDown(client.close);
    reader = JsonRpcTransactionConfirmationReader(
      client: JsonRpcClient(
        Uri.https('rpc.example'),
        deserializer: const TestJsonDeserializer(),
        client: client,
      ),
      webSocketClient: socket,
    );
  });

  test('finalizes from the socket and keeps the execution slot', () async {
    final values = StreamIterator(reader.watchBySignature(signature));
    addTearDown(values.cancel);
    socket.reconnect();
    expect(await values.moveNext(), isTrue);
    expect(
      values.current?.confirmationStatus,
      TransactionConfirmationStatus.confirmed,
    );
    socket.notify(TransactionConfirmationStatus.finalized);
    expect(await values.moveNext(), isTrue);
    expect(
      values.current?.confirmationStatus,
      TransactionConfirmationStatus.finalized,
    );
    expect(values.current?.slot, Slot(42));
    expect(await values.moveNext(), isFalse);
    expect(socket.cancelled, isTrue);
    expect(calls, 1);
  });

  test('uses notifications without polling while connected', () {
    fakeAsync((time) {
      statuses = [null];
      final values = <TransactionConfirmation?>[];
      reader.watchBySignature(signature).listen(values.add);
      time.flushMicrotasks();
      expect(calls, 0);
      socket.reconnect();
      time.elapse(const Duration(minutes: 1));
      expect(values, [null]);
      socket.notify(
        TransactionConfirmationStatus.confirmed,
        err: 'AccountInUse',
      );
      time.flushMicrotasks();
      expect(
        values.last?.confirmationStatus,
        TransactionConfirmationStatus.confirmed,
      );
      expect(values.last?.slot, isNull);
      expect(
        values.last?.err,
        const TransactionExecutionError.transaction('AccountInUse'),
      );
      socket.notify(
        TransactionConfirmationStatus.finalized,
        err: 'AccountInUse',
      );
      time.flushMicrotasks();
      expect(
        values.last?.confirmationStatus,
        TransactionConfirmationStatus.finalized,
      );
      expect(
        values.last?.err,
        const TransactionExecutionError.transaction('AccountInUse'),
      );
      expect(socket.cancelled, isTrue);
      expect(calls, 1);
    });
  });

  test('does not wait for or regress to an older HTTP snapshot', () {
    fakeAsync((time) {
      pending = Completer<void>();
      statuses = [null];
      final values = <TransactionConfirmation?>[];
      reader.watchBySignature(signature).listen(values.add);
      socket.reconnect();
      time.flushMicrotasks();
      expect(calls, 1);
      socket.notify(TransactionConfirmationStatus.confirmed);
      time.flushMicrotasks();
      expect(
        values.single?.confirmationStatus,
        TransactionConfirmationStatus.confirmed,
      );
      pending!.complete();
      time.flushMicrotasks();
      expect(values, hasLength(1));
      socket.notify(TransactionConfirmationStatus.finalized);
      time.flushMicrotasks();
      expect(socket.cancelled, isTrue);
    });
  });

  test('catches up on reconnect and stops fallback polling', () {
    fakeAsync((time) {
      statuses = [null];
      final values = <TransactionConfirmation?>[];
      reader.watchBySignature(signature).listen(values.add);
      socket.reconnect();
      time.flushMicrotasks();
      socket.disconnect();
      time.flushMicrotasks();
      expect(calls, 2);
      statuses = [status];
      socket.reconnect();
      time.elapse(const Duration(minutes: 1));
      expect(calls, 3);
      expect(
        values.last?.confirmationStatus,
        TransactionConfirmationStatus.confirmed,
      );
      status['confirmationStatus'] = 'finalized';
      socket.reconnect();
      time.flushMicrotasks();
      expect(
        values.last?.confirmationStatus,
        TransactionConfirmationStatus.finalized,
      );
      expect(socket.cancelled, isTrue);
    });
  });

  test('polls on a stalled connection and preserves failed execution', () {
    fakeAsync((time) {
      statuses = [null];
      final values = <TransactionConfirmation?>[];
      reader.watchBySignature(signature).listen(values.add);
      time.elapse(const Duration(seconds: 5));
      expect(values, [null]);
      status['confirmationStatus'] = 'processed';
      statuses = [status];
      time.elapse(const Duration(seconds: 5));
      expect(
        values.last?.confirmationStatus,
        TransactionConfirmationStatus.processed,
      );
      time.elapse(const Duration(seconds: 5));
      expect(values, hasLength(2));
      status['confirmationStatus'] = 'finalized';
      status['err'] = 'BlockhashNotFound';
      time.elapse(const Duration(seconds: 5));
      expect(
        values.last?.err,
        const TransactionExecutionError.transaction('BlockhashNotFound'),
      );
      expect(socket.cancelled, isTrue);
    });
  });

  test('reports malformed responses and emits unchanged data on recovery', () {
    fakeAsync((time) {
      final values = <TransactionConfirmation?>[];
      final errors = <Object>[];
      final subscription = reader
          .watchBySignature(signature)
          .listen(
            values.add,
            onError: errors.add,
          );
      socket.reconnect();
      time.elapse(Duration.zero);
      statuses = [];
      socket.reconnect();
      time.elapse(Duration.zero);
      expect(errors.single, isA<TransactionConfirmationReadFailed>());
      statuses = [status];
      socket.reconnect();
      time.elapse(Duration.zero);
      expect(values, hasLength(2));
      expect(values.first, values.last);
      subscription.cancel();
      time.elapse(const Duration(minutes: 1));
      expect(socket.cancelled, isTrue);
      expect(calls, 3);
    });
  });
}
