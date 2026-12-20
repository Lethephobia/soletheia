import 'dart:convert';
import 'dart:typed_data';

import 'package:bs58/bs58.dart';

import '../json_rpc_client.dart';
import '../json_rpc_exception.dart';
import '../json_rpc_method.dart';
import 'token_account_rpc.dart';

class SimulateMetadataEmit extends JsonRpcMethod<Uint8List?> {
  const SimulateMetadataEmit({
    required this.address,
    required this.owner,
    required this.feePayer,
    this.minContextSlot,
    this.start,
    this.end,
  }) : super('simulateTransaction');

  final String address;
  final String owner;
  final String feePayer;
  final int? minContextSlot;
  final int? start;
  final int? end;

  // First eight bytes of sha256("spl_token_metadata_interface:emitter").
  static const _discriminator = [250, 166, 180, 250, 13, 12, 184, 70];

  static List<int> _offset(int? value) {
    if (value == null) return [0];
    final bytes = ByteData(8)..setUint64(0, value, Endian.little);
    return [1, ...bytes.buffer.asUint8List()];
  }

  @override
  List<Object?> get params {
    final data = [..._discriminator, ..._offset(start), ..._offset(end)];
    // Legacy message with one fee payer and two read-only accounts.
    final transaction = [
      1, ...Uint8List(64), // One empty signature for simulation.
      1, 0, 2, 3,
      ...base58.decode(feePayer),
      ...base58.decode(address),
      ...base58.decode(owner),
      ...Uint8List(32), // Replaced by the RPC node.
      1, 2, 1, 1, data.length, ...data,
    ];
    return [
      base64Encode(transaction),
      {
        'encoding': 'base64',
        'commitment': TokenAccountRpc.commitment,
        'replaceRecentBlockhash': true,
        'sigVerify': false,
        if (minContextSlot != null) 'minContextSlot': minContextSlot,
      },
    ];
  }

  Future<Uint8List?> read(
    JsonRpcClient client, {
    bool Function()? isCancelled,
  }) async {
    final full = (await client.call(this, isCancelled: isCancelled)).result;
    if (full != null) return full;

    // Return data is limited to 1024 bytes. For larger metadata, read only
    // the Borsh prefix through the URI, skipping arbitrary additional fields.
    Future<Uint8List?> range(int start, int end) async {
      final response = await client.call(
        SimulateMetadataEmit(
          address: address,
          owner: owner,
          feePayer: feePayer,
          minContextSlot: minContextSlot,
          start: start,
          end: end,
        ),
        isCancelled: isCancelled,
      );
      final bytes = response.result;
      return bytes?.length == end - start ? bytes : null;
    }

    final prefix = await range(0, 68);
    if (prefix == null) return null;
    final result = BytesBuilder()..add(prefix);
    var length = ByteData.sublistView(prefix).getUint32(64, Endian.little);
    for (var field = 0; field < 3; field++) {
      final end = result.length + length;
      if (end > 10 * 1024 * 1024) return null; // Maximum account size.
      while (result.length < end) {
        final next = (end - result.length).clamp(1, 1024);
        final bytes = await range(result.length, result.length + next);
        if (bytes == null) return null;
        result.add(bytes);
      }
      if (field < 2) {
        final size = await range(result.length, result.length + 4);
        if (size == null) return null;
        result.add(size);
        length = ByteData.sublistView(size).getUint32(0, Endian.little);
      }
    }
    return result.takeBytes();
  }

  @override
  Uint8List? decodeResult(Object? json) {
    if (json case {'context': {'slot': final int slot}}) {
      if (slot < (minContextSlot ?? 0)) throw const JsonRpcInvalidResponse();
    } else {
      throw const JsonRpcInvalidResponse();
    }
    if (json case {
      'value': {
        'err': null,
        'returnData': {
          'programId': final String program,
          'data': [final String encoded, 'base64'],
        },
      },
    }) {
      if (program != owner) return null;
      return base64Decode(encoded);
    }
    if (json case {'value': {'err': _}}) return null;
    throw const JsonRpcInvalidResponse();
  }
}
