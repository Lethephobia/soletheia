import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'cluster_mints_query.freezed.dart';

@Freezed(copyWith: false)
sealed class ClusterMintsQuery with _$ClusterMintsQuery {
  const factory ClusterMintsQuery({
    required Cluster cluster,
    required Set<MintAccountAddress> mints,
  }) = _ClusterMintsQuery;
}
