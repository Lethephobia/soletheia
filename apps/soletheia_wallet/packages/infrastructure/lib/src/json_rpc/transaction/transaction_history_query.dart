import 'dart:collection';
import 'dart:math' as math;

import 'package:application/account.dart';
import 'package:application/network.dart';
import 'package:application/transaction.dart';

import '../json_rpc_client.dart';
import '../json_rpc_exception.dart';
import 'get_signatures_for_address.dart';

/// Reads adjacent windows using the RPC's newest-first traversal.
class TransactionHistoryQuery {
  TransactionHistoryQuery(this.client, this.address);

  final JsonRpcClient client;
  final AccountAddress address;
  static const commitment = 'confirmed';
  static const _maxLimit = TransactionHistoryWindowLimit.maxValue;

  Slot? minContextSlot;
  bool _cancelled = false;

  void cancel() => _cancelled = true;

  Future<TransactionHistoryWindow> read(
    TransactionHistoryWindowRequest window, {
    TransactionHistoryWindow? previous,
  }) async {
    try {
      switch (window) {
        case LatestTransactionHistory(:final limit):
          if (previous != null && previous.entries.isNotEmpty) {
            return await _refreshLatest(previous, limit.value);
          }
          return await _older(null, limit.value);
        case OlderTransactionHistory(:final cursor, :final limit):
          return await _older(cursor, limit.value);
        case NewerTransactionHistory(:final cursor, :final limit):
          return await _newer(cursor, limit.value);
      }
    } on TransactionHistoryReaderException {
      rethrow;
    } on Exception catch (error) {
      throw TransactionHistoryReadFailed(error);
    }
  }

  Future<List<TransactionHistoryEntry>> _page(
    int limit, {
    TransactionSignature? before,
    TransactionSignature? until,
  }) async {
    final result = await client.call(
      GetSignaturesForAddress(
        address,
        before: before,
        until: until,
        limit: limit,
        commitment: commitment,
        minContextSlot: minContextSlot,
      ),
      isCancelled: () => _cancelled,
    );
    return result.result;
  }

  Future<TransactionHistoryWindow> _older(
    TransactionSignature? before,
    int limit,
  ) async {
    final entries = await _page(math.min(limit + 1, _maxLimit), before: before);
    var hasOlder = entries.length > limit;
    // A full 1,000-entry response leaves no room for the lookahead.
    if (!_cancelled && entries.length == _maxLimit && limit == _maxLimit) {
      hasOlder = (await _page(1, before: entries.last.signature)).isNotEmpty;
    }
    return TransactionHistoryWindow(
      entries: entries.take(limit).toList(growable: false),
      hasOlder: hasOlder,
      hasNewer: before != null,
    );
  }

  Future<TransactionHistoryWindow> _newer(
    TransactionSignature cursor,
    int limit,
  ) async {
    final nearest = ListQueue<TransactionHistoryEntry>();
    var hasNewer = false;
    // Seeing the cursor proves adjacency. An exclusive RPC 'until' alone
    // cannot distinguish an exhausted page from an unavailable signature.
    await for (final page in _pages(limit)) {
      for (final entry in page) {
        if (entry.signature == cursor) {
          return TransactionHistoryWindow(
            entries: nearest.toList(growable: false),
            hasOlder: true,
            hasNewer: hasNewer,
          );
        }
        if (nearest.length == limit) {
          nearest.removeFirst();
          hasNewer = true;
        }
        nearest.addLast(entry);
      }
    }
    throw TransactionHistoryCursorUnavailable(cursor);
  }

  Future<TransactionHistoryWindow> _refreshLatest(
    TransactionHistoryWindow previous,
    int limit,
  ) async {
    // Refresh all unfinalized entries as well as the head. Once the ranges
    // overlap at a finalized entry, the rest of the saved tail can be reused.
    final anchorIndex = previous.entries.indexWhere(
      (entry) =>
          entry.confirmationStatus == TransactionConfirmationStatus.finalized,
    );
    final index = anchorIndex < 0 ? previous.entries.length - 1 : anchorIndex;
    final anchor = previous.entries[index];
    // Include the overlap itself, while avoiding a read far into the saved tail.
    final until = anchorIndex >= 0 && index + 1 < previous.entries.length
        ? previous.entries[index + 1].signature
        : null;
    final oldestSlot = previous.entries.last.slot;
    final entries = <TransactionHistoryEntry>[];
    await for (final page in _pages(limit, until: until)) {
      for (final entry in page) {
        if (anchorIndex >= 0 && entry.slot.isBefore(anchor.slot)) {
          throw TransactionHistoryCursorUnavailable(anchor.signature);
        }
        if (entry.slot.isBefore(oldestSlot) && entries.length >= limit) {
          // The confirmed entries at the old boundary have left the fork.
          return TransactionHistoryWindow(
            entries: entries,
            hasOlder: true,
            hasNewer: false,
          );
        }
        entries.add(entry);
        if (entry.signature == anchor.signature) {
          entries.addAll(previous.entries.skip(index + 1));
          return TransactionHistoryWindow(
            entries: entries,
            hasOlder: previous.hasOlder,
            hasNewer: false,
          );
        }
      }
    }
    if (anchorIndex >= 0) {
      throw TransactionHistoryCursorUnavailable(anchor.signature);
    }
    return TransactionHistoryWindow(
      entries: entries,
      hasOlder: false,
      hasNewer: false,
    );
  }

  Stream<List<TransactionHistoryEntry>> _pages(
    int limit, {
    TransactionSignature? until,
  }) async* {
    var size = math.min(limit + 1, _maxLimit);
    TransactionSignature? before;
    final boundaries = <TransactionSignature>{};
    while (!_cancelled) {
      final page = await _page(size, before: before, until: until);
      if (_cancelled || page.isEmpty) return;
      if (!boundaries.add(page.last.signature)) {
        throw const JsonRpcInvalidResponse();
      }
      yield page;
      if (page.length < size) return;
      before = page.last.signature;
      size = _maxLimit;
    }
  }
}
