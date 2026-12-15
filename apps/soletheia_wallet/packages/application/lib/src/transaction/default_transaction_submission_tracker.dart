import 'dart:async';

import '../network/block_height.dart';
import 'blockhash_expiration_reader.dart';
import 'blockhash_expiration_reader_exception.dart';
import 'transaction_confirmation.dart';
import 'transaction_confirmation_reader.dart';
import 'transaction_confirmation_reader_exception.dart';
import 'transaction_confirmation_status.dart';
import 'transaction_signature.dart';
import 'transaction_submission_status.dart';
import 'transaction_submission_tracker.dart';
import 'transaction_submission_tracker_config.dart';
import 'transaction_submission_tracker_exception.dart';

class DefaultTransactionSubmissionTracker
    implements TransactionSubmissionTracker {
  DefaultTransactionSubmissionTracker({
    required this.confirmationReader,
    required this.expirationReader,
    TransactionSubmissionTrackerConfig? config,
  }) : config = config ?? TransactionSubmissionTrackerConfig();

  final TransactionConfirmationReader confirmationReader;
  final BlockhashExpirationReader expirationReader;
  final TransactionSubmissionTrackerConfig config;

  @override
  Stream<TransactionSubmissionStatus> watch(
    TransactionSignature signature, {
    required BlockHeight lastValidBlockHeight,
  }) {
    late final StreamController<TransactionSubmissionStatus> controller;
    StreamSubscription<TransactionConfirmation?>? confirmations;
    StreamSubscription<bool>? expiration;
    Timer? recheck;
    var delay = config.initialRecheckDelay;
    var current = const TransactionSubmissionStatus.pending();
    var recovering = false;

    bool isPending() {
      return controller.hasListener &&
          !controller.isClosed &&
          current is PendingTransactionSubmission;
    }

    void publish(TransactionSubmissionStatus status) {
      if (!controller.hasListener || controller.isClosed) return;
      if (!recovering && current == status) return;
      current = status;
      recovering = false;
      controller.add(status);
      if (status is FinalizedTransactionSubmission ||
          status is ExpiredTransactionSubmission) {
        unawaited(controller.close());
      }
    }

    void onConfirmation(TransactionConfirmation? value) {
      if (!controller.hasListener || controller.isClosed) return;
      switch (value?.confirmationStatus) {
        case TransactionConfirmationStatus.finalized:
          publish(TransactionSubmissionStatus.finalized(value!));
        case TransactionConfirmationStatus.confirmed:
          recheck?.cancel();
          unawaited(expiration?.cancel());
          expiration = null;
          publish(TransactionSubmissionStatus.confirmed(value!));
        case TransactionConfirmationStatus.processed:
        case null:
          if (current is PendingTransactionSubmission) publish(current);
      }
    }

    void onConfirmationError(Object error, StackTrace stack) {
      if (!controller.hasListener || controller.isClosed) return;
      recovering = true;
      controller.addError(
        error is TransactionConfirmationReaderException
            ? TransactionSubmissionConfirmationFailed(error)
            : error,
        stack,
      );
    }

    // A signature notification can lag behind the finalized height. Only
    // a fresh lookup after expiration can establish that it is still absent.
    Future<void> checkAfterExpiration() async {
      try {
        final status = await confirmationReader.fetchBySignature(signature);
        if (!isPending()) return;
        if (status == null) {
          publish(const TransactionSubmissionStatus.expired());
          return;
        }
        onConfirmation(status);
      } on TransactionConfirmationReaderException catch (error, stack) {
        if (!isPending()) return;
        onConfirmationError(error, stack);
      }
      if (!isPending()) return;
      // A processed transaction can still be confirmed or dropped.
      recheck = Timer(delay.value, checkAfterExpiration);
      delay = delay.next(max: config.maxRecheckDelay);
    }

    controller = StreamController(
      onListen: () {
        controller.add(current);
        confirmations = confirmationReader
            .watchBySignature(signature)
            .listen(
              onConfirmation,
              onError: onConfirmationError,
            );
        expiration = expirationReader
            .watch(lastValidBlockHeight: lastValidBlockHeight)
            .listen(
              (expired) {
                if (!isPending()) return;
                if (expired) {
                  unawaited(checkAfterExpiration());
                } else {
                  publish(current);
                }
              },
              onError: (Object error, StackTrace stack) {
                if (!isPending()) return;
                recovering = true;
                controller.addError(
                  error is BlockhashExpirationReaderException
                      ? TransactionSubmissionExpirationFailed(error)
                      : error,
                  stack,
                );
              },
            );
      },
      onCancel: () async {
        recheck?.cancel();
        await Future.wait([
          if (confirmations != null) confirmations!.cancel(),
          if (expiration != null) expiration!.cancel(),
        ]);
      },
    );
    return controller.stream;
  }
}
