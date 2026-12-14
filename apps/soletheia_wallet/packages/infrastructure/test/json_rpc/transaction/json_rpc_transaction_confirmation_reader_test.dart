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

class _Socket extends JsonRpcWebSocketClient {
  _Socket() : super(Uri.parse('ws://localhost'));

  late void Function() notify;
  late void Function() reconnect;
  bool cancelled = false;

  @override
  Stream<JsonRpcSubscriptionEvent<K, T>> subscribe<K extends Object, T>(
    Map<K, JsonRpcSubscription<T>> requests,
  ) {
    final entry = requests.entries.single;
    expect(entry.value.method, 'signatureSubscribe');
    expect(entry.value.params, [
      (entry.key as TransactionSignature).toBase58(),
      {'commitment': 'finalized'},
    ]);
    final events = StreamController<JsonRpcSubscriptionEvent<K, T>>(
      onCancel: () => cancelled = true,
    );
    notify = () {
      final result = entry.value.decodeNotification({
        'context': {'slot': 90},
        'value': {'err': null},
      });
      events.add(JsonRpcNotification(entry.key, result));
    };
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

  setUp(() {
    calls = 0;
    socket = _Socket();
    status = {'slot': 42, 'err': null, 'confirmationStatus': 'confirmed'};
    statuses = [status];
    final client = MockClient((request) async {
      calls++;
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
      client: JsonRpcClient(Uri.https('rpc.example'), client: client),
      webSocketClient: socket,
    );
  });

  test('refreshes on notification and closes after finalization', () async {
    final values = StreamIterator(reader.watchBySignature(signature));
    addTearDown(values.cancel);
    expect(await values.moveNext(), isTrue);
    expect(
      values.current?.confirmationStatus,
      TransactionConfirmationStatus.confirmed,
    );
    status['confirmationStatus'] = 'finalized';
    socket.notify();
    expect(await values.moveNext(), isTrue);
    expect(
      values.current?.confirmationStatus,
      TransactionConfirmationStatus.finalized,
    );
    expect(values.current?.slot, Slot(42));
    expect(await values.moveNext(), isFalse);
    expect(socket.cancelled, isTrue);
    expect(calls, 2);
  });

  test('polls without notifications and preserves failed execution', () {
    fakeAsync((time) {
      statuses = [null];
      final values = <TransactionConfirmation?>[];
      reader.watchBySignature(signature).listen(values.add);
      time.elapse(Duration.zero);
      expect(values, [null]);
      status['confirmationStatus'] = 'processed';
      statuses = [status];
      socket.reconnect();
      time.elapse(Duration.zero);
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
