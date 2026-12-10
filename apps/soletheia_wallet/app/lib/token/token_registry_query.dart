import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'token_registry_query.freezed.dart';

@Freezed(copyWith: false)
sealed class TokenRegistryQuery with _$TokenRegistryQuery {
  const factory TokenRegistryQuery({
    required Cluster cluster,
    required Set<MintAccountAddress> mints,
  }) = _TokenRegistryQuery;
}
