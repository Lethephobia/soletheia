import 'vanity_address_pattern.dart';
import 'vanity_search_estimate.dart';

/// Estimates the difficulty of finding an Ed25519 wallet address.
///
/// The probability model assumes independent, uniformly distributed 32-byte
/// candidates. A pattern that isolates one invalid Ed25519 public key has
/// probability zero. Positive probabilities are estimates of key generation.
abstract interface class VanitySearchEstimator {
  /// Estimates the chance of matching [pattern] and the expected attempts.
  ///
  /// A positive [attemptsPerSecond] also yields estimated search times.
  /// The rate must be finite and nonnegative when supplied.
  VanitySearchEstimate estimate(
    VanityAddressPattern pattern, {
    double? attemptsPerSecond,
  });
}
