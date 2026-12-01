import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'token_display_info_query.dart';
import 'token_display_info_resolver.dart';

part 'token_display_infos.g.dart';

@riverpod
Future<Map<MintAccountAddress, TokenDisplayInfo>> tokenDisplayInfos(
  Ref ref,
  TokenDisplayInfoQuery query,
) {
  return ref
      .watch(tokenDisplayInfoResolverProvider(query.cluster))
      .resolveMany(query.cluster, query.mints);
}
