import 'recheck_delay.dart';
import 'transaction_submission_tracker_config_exception.dart';

class TransactionSubmissionTrackerConfig {
  TransactionSubmissionTrackerConfig({
    RecheckDelay? initialRecheckDelay,
    RecheckDelay? maxRecheckDelay,
  }) : initialRecheckDelay =
           initialRecheckDelay ?? RecheckDelay(const Duration(seconds: 1)),
       maxRecheckDelay =
           maxRecheckDelay ?? RecheckDelay(const Duration(seconds: 30)) {
    if (this.initialRecheckDelay.value > this.maxRecheckDelay.value) {
      throw InitialRecheckDelayExceedsMax(
        this.initialRecheckDelay,
        this.maxRecheckDelay,
      );
    }
  }

  /// Delay between status checks when the blockhash has expired but the
  /// transaction may already have landed.
  final RecheckDelay initialRecheckDelay;
  final RecheckDelay maxRecheckDelay;
}
