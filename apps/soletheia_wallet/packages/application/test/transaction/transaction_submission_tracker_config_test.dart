import 'package:application/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('uses one second initially and a thirty-second cap by default', () {
    final config = TransactionSubmissionTrackerConfig();
    expect(config.initialRecheckDelay.value, const Duration(seconds: 1));
    expect(config.maxRecheckDelay.value, const Duration(seconds: 30));
  });

  test('allows a fixed recheck interval', () {
    final delay = RecheckDelay(const Duration(milliseconds: 250));
    final config = TransactionSubmissionTrackerConfig(
      initialRecheckDelay: delay,
      maxRecheckDelay: delay,
    );
    expect(config.initialRecheckDelay, delay);
    expect(config.maxRecheckDelay, delay);
  });

  test('rejects an initial delay above the configured maximum', () {
    final initial = RecheckDelay(const Duration(seconds: 3));
    final max = RecheckDelay(const Duration(seconds: 2));
    expect(
      () => TransactionSubmissionTrackerConfig(
        initialRecheckDelay: initial,
        maxRecheckDelay: max,
      ),
      throwsA(
        isA<InitialRecheckDelayExceedsMax>()
            .having(
              (e) => e.initialRecheckDelay,
              'initialRecheckDelay',
              initial,
            )
            .having((e) => e.maxRecheckDelay, 'maxRecheckDelay', max),
      ),
    );
  });
}
