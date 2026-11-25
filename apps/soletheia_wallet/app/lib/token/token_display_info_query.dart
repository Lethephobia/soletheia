import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:collection/collection.dart';

final class TokenDisplayInfoQuery {
  TokenDisplayInfoQuery(this.cluster, Set<MintAccount> mints)
    : mints = Set.unmodifiable(mints);

  final Cluster cluster;
  final Set<MintAccount> mints;

  // Only the mint address and metadata affect the display info resolver.
  static final _mintEquality = SetEquality(
    EqualityBy((MintAccount mint) => (mint.address, mint.metadata)),
  );

  @override
  bool operator ==(Object other) {
    return other is TokenDisplayInfoQuery &&
        cluster == other.cluster &&
        _mintEquality.equals(mints, other.mints);
  }

  @override
  int get hashCode => Object.hash(cluster, _mintEquality.hash(mints));
}
