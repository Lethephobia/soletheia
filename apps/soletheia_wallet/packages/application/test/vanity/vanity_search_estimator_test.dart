import 'dart:math' as math;

import 'package:application/application.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const VanitySearchEstimator estimator = DefaultVanitySearchEstimator();
  // Public key from RFC 8032 section 7.1, test 1, encoded in Base58.
  const validAddress = 'FVen3X669xLzsi6N2V91DoiyzHzg1uAgqiT8jZ9nS96Z';
  final space = BigInt.one << 256;

  double probability({String prefix = '', String suffix = ''}) {
    return estimator
        .estimate(VanityAddressPattern(prefix: prefix, suffix: suffix))
        .matchProbability;
  }

  test(
    'leading ones count zero bytes, and the zero public key is impossible',
    () {
      expect(probability(prefix: '1'), 1 / 256);
      expect(probability(prefix: '11'), 1 / 65536);
      expect(probability(prefix: '1' * 32), 0);
      expect(probability(prefix: '1' * 33), 0);
      expect(probability(prefix: 'A'), greaterThan(probability(prefix: 'a')));
    },
  );

  test('clips overlapping patterns at the 32-byte upper bound', () {
    // Base58 encoding of 32 bytes of 0xff.
    const largest = 'JEKNVnkbo3jma5nREBBJCDoXFVeKkD56V3xKrvRmWxFG';
    final prefix = largest.substring(0, 42);
    final suffix = largest.substring(40);
    // All 0xff is a noncanonical compressed point.
    expect(probability(prefix: prefix, suffix: suffix), 0);
    expect(
      probability(prefix: largest.substring(0, 43), suffix: 'F'),
      BigInt.two / space,
    );
    expect(
      probability(prefix: prefix, suffix: '${suffix.substring(0, 3)}H'),
      0,
    );
  });

  test('counts suffix residues across the whole 32-byte range', () {
    // Every address is longer than this suffix. "ab" has digits 33 and 34.
    final residue = BigInt.from(33 * 58 + 34);
    final count =
        BigInt.one + (space - BigInt.one - residue) ~/ BigInt.from(58 * 58);
    expect(probability(suffix: 'ab'), count / space);
  });

  test(
    'matches joint prefix and suffix counts against independent enumeration',
    () {
      // With 31 leading zero bytes, all 256 possible final bytes can be enumerated.
      const digits = VanityAddressPattern.alphabet;
      final prefix = '1' * 31;
      final addresses = [
        for (var byte = 0; byte <= 255; byte++)
          prefix +
              (byte < 58
                  ? digits[byte]
                  : digits[byte ~/ 58] + digits[byte % 58]),
      ];
      for (final extra in ['', '2', 'z']) {
        for (final suffix in ['2', 'zz']) {
          final start = prefix + extra;
          final count = addresses
              .where((s) => s.startsWith(start) && s.endsWith(suffix))
              .length;
          expect(
            probability(prefix: start, suffix: suffix),
            BigInt.from(count) / space,
            reason: 'prefix $start, suffix $suffix',
          );
        }
      }
    },
  );

  test('estimates geometric percentiles using whole attempts and measured throughput', () {
    final pattern = VanityAddressPattern(suffix: 'ab');
    final estimate = estimator.estimate(pattern, attemptsPerSecond: 100);
    expect(estimate.expectedAttempts, closeTo(3364, 1e-9));
    expect(estimate.medianSeconds, 23.32);
    expect(estimate.percentile95Seconds, 100.77);
    for (final rate in [null, 0.0]) {
      final preview = estimator.estimate(pattern, attemptsPerSecond: rate);
      expect(preview.expectedAttempts, estimate.expectedAttempts);
      expect(preview.medianSeconds, isNull);
      expect(preview.percentile95Seconds, isNull);
    }
    expect(
      estimator.estimate(pattern, attemptsPerSecond: 200).medianSeconds,
      estimate.medianSeconds! / 2,
    );
  });

  test('distinguishes impossible patterns from very unlikely ones', () {
    final impossible = estimator.estimate(
      VanityAddressPattern(suffix: 'z' * 44),
      attemptsPerSecond: 100,
    );
    expect(impossible.matchProbability, 0);
    expect(impossible.expectedAttempts, double.infinity);
    expect(impossible.medianSeconds, double.infinity);
    expect(impossible.percentile95Seconds, double.infinity);

    final full = validAddress;
    final rare = estimator.estimate(
      VanityAddressPattern(prefix: full, suffix: full),
      attemptsPerSecond: 1,
    );
    expect(rare.expectedAttempts, space.toDouble());
    expect(rare.medianSeconds! / space.toDouble(), closeTo(math.ln2, 1e-12));
    expect(
      rare.percentile95Seconds! / space.toDouble(),
      closeTo(math.log(20), 1e-12),
    );
  });

  test('validates the point when prefix and suffix isolate one address', () {
    final invalidAddresses = [
      '4uQeVj5tqViQh7yWWGStvkEG1Zmhx6uasJtWCJziofM', // Identity.
      '8opHzTAnfzRpPEx21XtnrVTX28YQuCpAjcn1PczScKh', // Off curve.
      '2XQFpMbzZ3UvLvXX3cFFrjfRc2Un2D568ixD4rh57LFW', // Mixed order.
      'JEKNVnkbo3jma5nREBBJCDoXFVeKkD56V3xKrvRmWxFG', // Noncanonical.
    ];
    for (final address in [validAddress, ...invalidAddresses]) {
      // Together the two fragments cover the address at its full length.
      final split = address.length ~/ 2;
      final pattern = VanityAddressPattern(
        prefix: address.substring(0, split + 4),
        suffix: address.substring(split),
      );
      final estimate = estimator.estimate(pattern, attemptsPerSecond: 100);
      if (address == validAddress) {
        expect(estimate.matchProbability, BigInt.one / space);
        expect(estimate.percentile95Seconds!.isFinite, isTrue);
      } else {
        expect(estimate.matchProbability, 0, reason: address);
        expect(estimate.expectedAttempts, double.infinity);
        expect(estimate.medianSeconds, double.infinity);
        expect(estimate.percentile95Seconds, double.infinity);
      }
    }
  });

  test('rejects negative and nonfinite throughput', () {
    for (final rate in [-1.0, double.infinity, double.nan]) {
      expect(() {
        estimator.estimate(
          VanityAddressPattern(prefix: 'a'),
          attemptsPerSecond: rate,
        );
      }, throwsArgumentError);
    }
  });
}
