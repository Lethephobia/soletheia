import 'dart:convert';
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

import 'json_rpc_account_batch.dart';
import 'json_rpc_client_config.dart';
import 'json_rpc_exception.dart';
import 'json_rpc_method.dart';
import 'json_rpc_response.dart';

class JsonRpcClient {
  JsonRpcClient(
    this.endpoint, {
    required this._client,
    this.config = const JsonRpcClientConfig(),
  });

  late final accounts = JsonRpcAccountBatch(this);
  final Uri endpoint;
  final http.Client _client;
  final JsonRpcClientConfig config;
  DateTime? _retryAt;

  Future<JsonRpcResponse<T>> call<T>(JsonRpcMethod<T> method) async {
    for (var attempt = 0; ; attempt++) {
      try {
        return await _callOnce(method);
      } on JsonRpcServerError catch (error) {
        if (error.code != JsonRpcServerError.minContextSlotNotReached ||
            attempt >= config.minContextSlotRetryDelays.length) {
          rethrow;
        }
        await Future<void>.delayed(config.minContextSlotRetryDelays[attempt]);
      }
    }
  }

  Future<JsonRpcResponse<T>> _callOnce<T>(JsonRpcMethod<T> method) async {
    // Another in-flight response can extend the wait while this call is asleep.
    for (var retryAt = _retryAt; retryAt != null; retryAt = _retryAt) {
      final remaining = retryAt.difference(clock.now());
      if (remaining <= Duration.zero) {
        _retryAt = null;
        break;
      }
      await Future<void>.delayed(remaining);
    }
    final id = const Uuid().v4();
    final response = await _client
        .post(
          endpoint,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(method.toJson(id)),
        )
        .timeout(config.timeout);
    if (response.statusCode == HttpStatus.tooManyRequests) {
      for (final header in response.headers.entries) {
        if (header.key.toLowerCase() == HttpHeaders.retryAfterHeader) {
          _respectRetryAfter(header.value.trim());
          break;
        }
      }
    }
    if (response.statusCode != 200) throw JsonRpcHttpError(response.statusCode);
    final rawResult = JsonRpcResponse.readResult(
      method.decodeEnvelope(utf8.decode(response.bodyBytes)),
      requestId: id,
    );
    return JsonRpcResponse(method.decodeResult(rawResult));
  }

  void _respectRetryAfter(String value) {
    final now = clock.now();
    final DateTime deadline;
    if (RegExp(r'^[0-9]+$').hasMatch(value)) {
      final seconds = int.tryParse(value);
      // DateTime supports up to 100 million days after the epoch.
      const maxEpochSeconds = 100000000 * Duration.secondsPerDay;
      final nowSeconds =
          now.millisecondsSinceEpoch ~/ Duration.millisecondsPerSecond;
      if (seconds == null || seconds >= maxEpochSeconds - nowSeconds) {
        return;
      }
      deadline = now.add(Duration(seconds: seconds));
    } else {
      try {
        deadline = HttpDate.parse(value);
      } on HttpException {
        return;
      }
    }
    if (deadline.isAfter(_retryAt ?? now)) _retryAt = deadline;
  }
}
