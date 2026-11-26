import 'dart:math' as math;
import 'dart:typed_data';

import 'package:edwards25519/edwards25519.dart' show Point, Scalar;
import 'package:flutter/foundation.dart' show listEquals;

import '../account/account_address.dart';
import 'vanity_address_pattern.dart';
import 'vanity_search_estimate.dart';
import 'vanity_search_estimator.dart';

/// Estimates search difficulty by counting matching Base58 encodings.
///
/// If the pattern selects exactly one byte string, validates that candidate
/// as an Ed25519 public key.
final class DefaultVanitySearchEstimator implements VanitySearchEstimator {
  const DefaultVanitySearchEstimator();

  static final _radix = BigInt.from(VanityAddressPattern.alphabet.length);
  static final _powers = List.generate(
    VanityAddressPattern.maxLength + 1,
    _radix.pow,
  );
  static final _addressCount = BigInt.one << (8 * AccountAddress.byteLength);
  static final _ranges = _addressRanges().toList();

  @override
  VanitySearchEstimate estimate(
    VanityAddressPattern pattern, {
    double? attemptsPerSecond,
  }) {
    if (attemptsPerSecond != null &&
        (!attemptsPerSecond.isFinite || attemptsPerSecond < 0)) {
      throw ArgumentError.value(
        attemptsPerSecond,
        'attemptsPerSecond',
        'Expected a finite nonnegative rate',
      );
    }
    final prefix = _decode(pattern.prefix);
    final suffix = _decode(pattern.suffix);
    final modulus = _powers[pattern.suffix.length];
    var matches = BigInt.zero;
    var candidate = BigInt.zero;
    for (final range in _ranges) {
      if (range.length < pattern.prefix.length ||
          range.length < pattern.suffix.length) {
        continue;
      }

      // The prefix selects an interval; the suffix selects a residue class.
      // Intersecting them also handles overlapping prefix and suffix digits.
      final scale = _powers[range.length - pattern.prefix.length];
      final lower = _max(prefix * scale, range.lower);
      final upper = _min((prefix + BigInt.one) * scale, range.upper);
      final first = lower + (suffix - lower) % modulus;
      if (first < upper) {
        candidate = first;
        matches += BigInt.one + (upper - BigInt.one - first) ~/ modulus;
      }
    }

    if (matches == BigInt.one && !_isValidPublicKey(candidate)) {
      matches = BigInt.zero;
    }

    final p = matches / _addressCount;
    // Stable log(1 - p) even when 1 - p rounds to one.
    final failure = 1 - p;
    final logFailure = failure == 1
        ? -p
        : math.log(failure) * (-p / (failure - 1));
    double? seconds(double missProbability) {
      if (attemptsPerSecond == null || attemptsPerSecond == 0) return null;
      if (matches == BigInt.zero) return double.infinity;
      final attempts = (math.log(missProbability) / logFailure).ceilToDouble();
      return attempts / attemptsPerSecond;
    }

    return VanitySearchEstimate(
      matchProbability: p,
      expectedAttempts: 1 / p,
      medianSeconds: seconds(0.5),
      percentile95Seconds: seconds(0.05),
    );
  }

  static bool _isValidPublicKey(BigInt candidate) {
    // Base58 treats the address bytes as big-endian. Restore all 32 bytes
    // before letting Ed25519 interpret the compressed point.
    final bytes = Uint8List(AccountAddress.byteLength);
    for (var i = bytes.length - 1; i >= 0; i--) {
      bytes[i] = candidate.toUnsigned(8).toInt();
      candidate >>= 8;
    }
    final point = Point.zero();
    try {
      point.setBytes(bytes);
    } on Exception {
      return false;
    }
    final identity = Point.newIdentityPoint();
    if (!listEquals(point.Bytes(), bytes) || point.equal(identity) == 1) {
      return false;
    }

    // Scalars are reduced modulo L. Compute [L]P as [L - 1]P + P
    // to reject small- and mixed-order points outside the prime subgroup.
    final orderMinusOne = Scalar()
      ..setCanonicalBytes(Scalar.scalarMinusOneBytes);
    final multiple = Point.zero()..scalarMult(orderMinusOne, point);
    multiple.add(multiple, point);
    return multiple.equal(identity) == 1;
  }

  static BigInt _max(BigInt a, BigInt b) => a > b ? a : b;

  static BigInt _min(BigInt a, BigInt b) => a < b ? a : b;

  static BigInt _decode(String digits) {
    var value = BigInt.zero;
    for (final digit in digits.split('')) {
      value =
          value * _radix +
          BigInt.from(VanityAddressPattern.alphabet.indexOf(digit));
    }
    return value;
  }

  static Iterable<({int length, BigInt lower, BigInt upper})>
  _addressRanges() sync* {
    // Base58 represents each leading zero byte by one extra '1'. The
    // all-zero address has no numeric digits and is exactly 32 ones.
    yield (
      length: AccountAddress.byteLength,
      lower: BigInt.zero,
      upper: BigInt.one,
    );
    for (var bytes = 1; bytes <= AccountAddress.byteLength; bytes++) {
      final byteLower = BigInt.one << (8 * (bytes - 1));
      final byteUpper = byteLower << 8;
      final zeros = AccountAddress.byteLength - bytes;
      for (
        var digits = 1;
        digits + zeros <= VanityAddressPattern.maxLength;
        digits++
      ) {
        final lower = _max(byteLower, _powers[digits - 1]);
        final upper = _min(byteUpper, _powers[digits]);
        if (lower < upper) {
          yield (length: zeros + digits, lower: lower, upper: upper);
        }
      }
    }
  }
}
