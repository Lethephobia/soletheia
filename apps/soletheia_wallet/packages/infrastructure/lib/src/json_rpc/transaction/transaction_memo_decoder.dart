import 'dart:convert';

import 'package:application/transaction.dart';

import '../json_rpc_exception.dart';

/// Decodes the length-prefixed Memo instructions in getSignaturesForAddress.
abstract final class TransactionMemoDecoder {
  static final _header = RegExp(r'\[([0-9]+)\] ');

  static List<TransactionMemo> decode(Object? raw) {
    if (raw == null) return const [];
    if (raw is! String) throw const JsonRpcInvalidResponse();
    if (!raw.startsWith('[')) return [TransactionMemo(raw)];

    final bytes = utf8.encode(raw);
    // Match ASCII headers at byte offsets, even after a multibyte memo.
    final wire = latin1.decode(bytes);
    final memos = <TransactionMemo>[];
    var offset = 0;
    while (true) {
      final match = _header.matchAsPrefix(wire, offset);
      if (match == null) break;
      final length = int.tryParse(match[1]!);
      if (length == null || length > bytes.length - match.end) break;
      final end = match.end + length;
      if (end < bytes.length && !wire.startsWith('; ', end)) break;

      // Include the space so a leading U+FEFF in the memo is kept as text.
      final text = utf8.decoder.convert(bytes, match.end - 1, end).substring(1);
      memos.add(TransactionMemo(text));
      if (end == bytes.length) return memos;
      offset = end + 2;
    }
    // Preserve the entire response if any boundary is inconsistent.
    return [TransactionMemo(raw)];
  }
}
