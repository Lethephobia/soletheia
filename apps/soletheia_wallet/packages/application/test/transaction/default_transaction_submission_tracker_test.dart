import 'dart:async';
import 'dart:typed_data';

import 'package:application/network.dart';
import 'package:application/transaction.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

class _Confirmations implements TransactionConfirmationReader {
  final changes = StreamController<TransactionConfirmation?>();
  final lookups = <Completer<TransactionConfirmation?>>[];
  final signatures = <TransactionSignature>[];

  @override
  Stream<TransactionConfirmation?> watchBySignature(
    TransactionSignature signature,
  ) {
    signatures.add(signature);
    return changes.stream;
  }

  @override
  Future<TransactionConfirmation?> fetchBySignature(
    TransactionSignature signature,
  ) {
    signatures.add(signature);
    final lookup = Completer<TransactionConfirmation?>();
    lookups.add(lookup);
    return lookup.future;
  }
}

class _Expiration implements BlockhashExpirationReader {
  final changes = StreamController<bool>();
  BlockHeight? height;

  @override
  Stream<bool> watch({required BlockHeight lastValidBlockHeight}) {
    height = lastValidBlockHeight;
    return changes.stream;
  }
}

void main() {
  final signature = TransactionSignature(Uint8List(64)..last = 4);
  final height = BlockHeight(BigInt.from(100));
  const pending = TransactionSubmissionStatus.pending();
  const expired = TransactionSubmissionStatus.expired();
  const processed = TransactionConfirmation(
    slot: null,
    confirmationStatus: TransactionConfirmationStatus.processed,
    err: null,
  );
  const failure = TransactionExecutionError.transaction('AccountInUse');
  const confirmed = TransactionConfirmation(
    slot: null,
    confirmationStatus: TransactionConfirmationStatus.confirmed,
    err: failure,
  );
  const finalized = TransactionConfirmation(
    slot: null,
    confirmationStatus: TransactionConfirmationStatus.finalized,
    err: failure,
  );
  late _Confirmations confirmations;
  late _Expiration expiration;
  late Stream<TransactionSubmissionStatus> stream;

  setUp(() {
    confirmations = _Confirmations();
    expiration = _Expiration();
    final tracker = DefaultTransactionSubmissionTracker(
      confirmationReader: confirmations,
      expirationReader: expiration,
    );
    stream = tracker.watch(signature, lastValidBlockHeight: height);
  });

  test(
    'stops checking expiration at confirmation and retains execution errors',
    () async {
      final values = StreamIterator(stream);
      addTearDown(values.cancel);
      expect(await values.moveNext(), isTrue);
      expect(values.current, pending);
      expect(expiration.height, height);
      expiration.changes.add(false);
      confirmations.changes.add(null);
      confirmations.changes.add(processed);
      confirmations.changes.add(confirmed);
      expect(await values.moveNext(), isTrue);
      expect(
        values.current,
        const TransactionSubmissionStatus.confirmed(confirmed),
      );
      expect(expiration.changes.hasListener, isFalse);
      expect(confirmations.changes.hasListener, isTrue);
      confirmations.changes.add(confirmed);
      confirmations.changes.add(null);
      confirmations.changes.add(finalized);
      expect(await values.moveNext(), isTrue);
      expect(
        values.current,
        const TransactionSubmissionStatus.finalized(finalized),
      );
      expect(await values.moveNext(), isFalse);
      expect(confirmations.changes.hasListener, isFalse);
      expect(confirmations.signatures, [signature]);
    },
  );

  test('finalization can arrive first and ends both subscriptions', () async {
    final result = stream.toList();
    confirmations.changes.add(finalized);
    expect(await result, [
      pending,
      const TransactionSubmissionStatus.finalized(finalized),
    ]);
    expect(expiration.changes.hasListener, isFalse);
    expect(confirmations.changes.hasListener, isFalse);
  });

  test(
    'only declares expiration after a fresh lookup returns no status',
    () async {
      final result = stream.toList();
      confirmations.changes.add(null);
      expiration.changes.add(true);
      await Future<void>.delayed(Duration.zero);
      expect(confirmations.signatures, [signature, signature]);
      confirmations.lookups.single.complete(null);
      expect(await result, [pending, expired]);
      expect(confirmations.changes.hasListener, isFalse);
      expect(expiration.changes.hasListener, isFalse);
    },
  );

  test(
    'a missed confirmation at the height boundary takes precedence',
    () async {
      final result = stream.toList();
      expiration.changes.add(true);
      await Future<void>.delayed(Duration.zero);
      confirmations.lookups.single.complete(confirmed);
      await Future<void>.delayed(Duration.zero);
      confirmations.changes.add(finalized);
      expect(await result, [
        pending,
        const TransactionSubmissionStatus.confirmed(confirmed),
        const TransactionSubmissionStatus.finalized(finalized),
      ]);
    },
  );

  test('a socket confirmation wins over a stale expiration lookup', () async {
    final result = stream.toList();
    expiration.changes.add(true);
    await Future<void>.delayed(Duration.zero);
    confirmations.changes.add(confirmed);
    await Future<void>.delayed(Duration.zero);
    confirmations.lookups.single.complete(null);
    confirmations.changes.add(finalized);
    expect(await result, [
      pending,
      const TransactionSubmissionStatus.confirmed(confirmed),
      const TransactionSubmissionStatus.finalized(finalized),
    ]);
  });

  test(
    'rechecks processed results and retries lookup errors without expiring',
    () {
      fakeAsync((time) {
        final values = <TransactionSubmissionStatus>[];
        final errors = <Object>[];
        final subscription = stream.listen(values.add, onError: errors.add);
        expiration.changes.add(true);
        time.flushMicrotasks();
        confirmations.lookups.single.complete(processed);
        time.flushMicrotasks();
        expect(values, [pending]);
        time.elapse(const Duration(seconds: 1));
        expect(confirmations.lookups, hasLength(2));
        final error = TransactionConfirmationReadFailed(Exception());
        confirmations.lookups.last.completeError(error);
        time.flushMicrotasks();
        expect(
          (errors.single as TransactionSubmissionConfirmationFailed).cause,
          same(error),
        );
        expect(values, [pending]);
        time.elapse(const Duration(seconds: 2));
        expect(confirmations.lookups, hasLength(3));
        confirmations.lookups.last.complete(finalized);
        time.flushMicrotasks();
        expect(
          values.last,
          const TransactionSubmissionStatus.finalized(finalized),
        );
        unawaited(subscription.cancel());
      });
    },
  );

  test('wraps read failures and emits pending again upon recovery', () async {
    final errors = <Object>[];
    final result = stream.handleError(errors.add).toList();
    final error = BlockhashExpirationReadFailed(Exception());
    expiration.changes.addError(error);
    expiration.changes.add(false);
    await Future<void>.delayed(Duration.zero);
    confirmations.changes.add(finalized);
    expect(await result, [
      pending,
      pending,
      const TransactionSubmissionStatus.finalized(finalized),
    ]);
    expect(
      (errors.single as TransactionSubmissionExpirationFailed).cause,
      same(error),
    );
  });

  test('cancelling stops both watches and all scheduled status checks', () {
    fakeAsync((time) {
      final subscription = stream.listen((_) {});
      expiration.changes.add(true);
      time.flushMicrotasks();
      confirmations.lookups.single.complete(processed);
      time.flushMicrotasks();
      unawaited(subscription.cancel());
      time.elapse(const Duration(minutes: 1));
      expect(confirmations.lookups, hasLength(1));
      expect(confirmations.changes.hasListener, isFalse);
      expect(expiration.changes.hasListener, isFalse);
    });
  });
}
