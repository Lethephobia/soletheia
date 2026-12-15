import 'recheck_delay.dart';

sealed class TransactionSubmissionTrackerConfigException implements Exception {
  const TransactionSubmissionTrackerConfigException();
}

final class InitialRecheckDelayExceedsMax
    extends TransactionSubmissionTrackerConfigException {
  const InitialRecheckDelayExceedsMax(
    this.initialRecheckDelay,
    this.maxRecheckDelay,
  );

  final RecheckDelay initialRecheckDelay;
  final RecheckDelay maxRecheckDelay;
}
