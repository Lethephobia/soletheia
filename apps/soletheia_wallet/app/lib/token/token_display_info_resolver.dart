import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'token_offchain_metadata_reader.dart';
import 'token_registry.dart';

part 'token_display_info_resolver.g.dart';

@riverpod
TokenDisplayInfoResolver tokenDisplayInfoResolver(Ref ref, Cluster cluster) {
  return DefaultTokenDisplayInfoResolver(
    ref.watch(tokenRegistryProvider),
    ref.watch(tokenOffchainMetadataReaderProvider(cluster)),
  );
}
