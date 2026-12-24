import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:collection/collection.dart';

final class TokenDisplayInfoQuery {
  TokenDisplayInfoQuery(this.cluster, Set<MintAccount> mints)
    : mints = Set.unmodifiable(mints);

  final Cluster cluster;
  final Set<MintAccount> mints;

  // Only these fields affect name, symbol and logo resolution.
  static final _mintEquality = SetEquality(
    EqualityBy((MintAccount mint) {
      final metadata = mint.metadata;
      return (mint.address, metadata?.name, metadata?.symbol, metadata?.uri);
    }),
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
