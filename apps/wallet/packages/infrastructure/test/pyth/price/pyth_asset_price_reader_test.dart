import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/network.dart';
import 'package:application/price.dart';
import 'package:application/token.dart';
import 'package:bs58/bs58.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:infrastructure/pyth.dart';
import 'package:infrastructure/rust.dart';
import 'package:test/test.dart';

class _Socket extends JsonRpcWebSocketClient {
  _Socket()
    : super(
        Uri.parse('ws://localhost'),
        deserializer: const RustJsonDeserializer(),
      );

  final events =
      StreamController<JsonRpcSubscriptionEvent<String, int>>.broadcast();
  final addresses = <String>[];

  @override
  Stream<JsonRpcSubscriptionEvent<K, T>> subscribe<K extends Object, T>(
    Map<K, JsonRpcSubscription<T>> requests,
  ) {
    for (final request in requests.values) {
      expect(request.method, 'accountSubscribe');
      addresses.add(request.params.first as String);
    }
    return events.stream.cast<JsonRpcSubscriptionEvent<K, T>>();
  }
}

void main() {
  setUpAll(initializeRust);
  tearDownAll(RustLib.dispose);

  const sol = Asset.sol();
  final usdc = Asset.token(
    MintAccountAddress(
      AccountAddress(
        base58.decode('EPjFWdd5AufqSSqeM2qN1xzybapC8G4wEGGkZwyTDt1v'),
      ),
    ),
  );
  final unknown = Asset.token(
    MintAccountAddress(AccountAddress(Uint8List(32))),
  );
  const solAddress = '7UVimffxr9ow1uXYxsr4LHAcV58mLzhmwaeKvJ1pjLiE';
  const usdcAddress = 'Dpw1EAVrSB1ibxiDQyTAW6Zip3J4Btk2x4SgApQCeFbX';
  const receiver = 'rec5EKMGg6MxZYaMdyBfgwp4d5rB9T1VQH5pJv5LtFJ';
  // Captured together from mainnet at slot 472173417 (PriceUpdateV2).
  const solData =
      'IvEjY51+9M1gMUcENA3t3zcf1CRyFI8kjp0abRpesqw6zYt/1dayQwHvDYtv2izrpB2hXUCV0do5Kg0vjtDGx7wPTPrIwoC1bdjWNKQBAAAAvR5ZAAAAAAD4////EqsBawAAAAARqwFrAAAAAEbFyqABAAAAmTlSAAAAAACUyiQcAAAAAAA=';
  const usdcData =
      'IvEjY51+9M2+k5qDCfVkBxh//zCsVLFpSYvpn22OG/1CRGgM1PfR4gHqoCDGHMR5cSgTRhzhU4lKlqbACyHtDPwnmNH5qenJStqo9QUAAAAA/1IAAAAAAAD4////KqsBawAAAAApqwFrAAAAAOWp9QUAAAAADzwAAAAAAAAByyQcAAAAAAA=';

  Map<String, Object> account(String encoded, {String owner = receiver}) {
    return {
      'lamports': 1000,
      'executable': false,
      'owner': owner,
      'data': [encoded, 'base64'],
    };
  }

  late _Socket socket;
  late Map<String, Map<String, Object>?> records;
  late List<int> minSlots;
  late List<List<String>> batches;
  var fail = false;
  late JsonRpcClient client;

  PythAssetPriceReader reader([Cluster cluster = Cluster.mainnet]) {
    return PythAssetPriceReader(
      cluster: cluster,
      client: client,
      webSocketClient: socket,
    );
  }

  setUp(() {
    socket = _Socket();
    addTearDown(socket.events.close);
    records = {solAddress: account(solData), usdcAddress: account(usdcData)};
    minSlots = [];
    batches = [];
    fail = false;
    final transport = MockClient((request) async {
      final body = jsonDecode(request.body) as Map;
      expect(body['method'], 'getMultipleAccounts');
      final params = body['params'] as List;
      final addresses = (params.first as List).cast<String>();
      batches.add(addresses);
      minSlots.add(params[1]['minContextSlot'] as int);
      expect(params[1]['commitment'], 'confirmed');
      if (fail) return http.Response('', 503);
      return http.Response(
        jsonEncode({
          'jsonrpc': '2.0',
          'id': body['id'],
          'result': {
            'context': {'slot': 100},
            'value': [for (final address in addresses) records[address]],
          },
        }),
        200,
      );
    });
    addTearDown(transport.close);
    client = JsonRpcClient(
      Uri.parse('https://rpc.test'),
      deserializer: const RustJsonDeserializer(),
      client: transport,
    );
  });

  test(
    'reads both verified USD feeds together and follows their updates',
    () async {
      final prices = StreamIterator(reader().watchMany({usdc, unknown, sol}));
      addTearDown(prices.cancel);
      expect(await prices.moveNext(), isTrue);
      expect(socket.addresses, unorderedEquals([solAddress, usdcAddress]));
      expect(batches.single, unorderedEquals([solAddress, usdcAddress]));
      expect(prices.current.keys, unorderedEquals([sol, usdc]));
      final first = prices.current[sol]!;
      expect(
        first.price,
        FiatPrice.usd(mantissa: BigInt.from(7049893592), exponent: -8),
      );
      expect(
        first.confidence,
        FiatPrice.usd(mantissa: BigInt.from(5840573), exponent: -8),
      );
      expect(
        first.publishedAt.value,
        DateTime.fromMillisecondsSinceEpoch(1795271442000, isUtc: true),
      );
      final usdcPrice = prices.current[usdc]!;
      expect(
        usdcPrice.price,
        FiatPrice.usd(mantissa: BigInt.from(99985626), exponent: -8),
      );
      expect(usdcPrice.confidence.currency, FiatCurrency.usd);

      final bytes = base64Decode(solData);
      final data = ByteData.sublistView(bytes);
      data.setInt64(93, 1795271443, Endian.little);
      data.setInt64(73, 9007199254740993, Endian.little);
      data.setInt64(81, -1, Endian.little); // u64::MAX
      records[solAddress] = account(base64Encode(bytes));
      socket.events.add(const JsonRpcNotification(solAddress, 42));
      expect(await prices.moveNext(), isTrue);
      final next = prices.current[sol]!;
      expect(next.price.mantissa, BigInt.parse('9007199254740993'));
      expect(next.confidence.mantissa, (BigInt.one << 64) - BigInt.one);
      expect(next.publishedAt.isAfter(first.publishedAt), isTrue);

      records[solAddress] = account(solData);
      socket.events.add(const JsonRpcNotification(solAddress, 40));
      expect(await prices.moveNext(), isTrue);
      expect(prices.current[sol], next);
      expect(minSlots, [0, 100, 100]);
      await prices.cancel();
      expect(socket.events.hasListener, isFalse);
    },
  );

  test(
    'omits absent, unverified and mismatched accounts independently',
    () async {
      final partial = base64Decode(solData)..[40] = 0;
      final wrongType = base64Decode(solData)..[0] = 0;
      for (final invalid in [
        null,
        account(solData, owner: solAddress),
        account(base64Encode(partial)),
        account(base64Encode(wrongType)),
        account(usdcData),
        account(base64Encode(base64Decode(solData).sublist(0, 100))),
      ]) {
        records[solAddress] = invalid;
        final values = await reader().watchMany({sol, usdc}).first;
        expect(values.keys, [usdc]);
      }
    },
  );

  test(
    'skips unsupported clusters, empty selections and unlisted mints',
    () async {
      for (final cluster in [Cluster.devnet, Cluster.testnet]) {
        expect(await reader(cluster).watchMany({sol, usdc}).single, isEmpty);
      }
      expect(await reader().watchMany({}).single, isEmpty);
      expect(await reader().watchMany({unknown}).single, isEmpty);
      expect(batches, isEmpty);
      expect(socket.addresses, isEmpty);
    },
  );

  test('recovers from a read failure on resubscription', () async {
    fail = true;
    final failure = Completer<Object>();
    final stream = reader().watchMany({sol}).handleError((Object error) {
      failure.complete(error);
    });
    final result = stream.first;
    expect(
      await failure.future,
      isA<AssetPriceReadFailed>().having(
        (e) => e.cause,
        'cause',
        isA<JsonRpcHttpError>(),
      ),
    );
    fail = false;
    socket.events.add(const JsonRpcSubscriptionsReady());
    expect((await result).keys, [sol]);
    expect(minSlots, [0, 0]);
  });
}
