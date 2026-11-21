import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'token_display_info_query.freezed.dart';

@Freezed(copyWith: false)
abstract class TokenDisplayInfoQuery with _$TokenDisplayInfoQuery {
  const factory TokenDisplayInfoQuery(Cluster cluster, Set<MintAccount> mints) =
      _TokenDisplayInfoQuery;
}
