import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../token/token_metadata_view_model.dart';

part 'nft_symbol_view_model.g.dart';

@riverpod
String? nftSymbolViewModel(
  Ref ref, {
  required TokenSymbol? symbol,
  required TokenMetadataUri? uri,
}) {
  final value = symbol?.value.trim();
  if (value != null && value.isNotEmpty) return value;
  if (uri == null) return null;
  final metadata = ref.watch(tokenMetadataViewModelProvider(uri)).metadata;
  final fallback = metadata?.symbol?.value.trim();
  return fallback == null || fallback.isEmpty ? null : fallback;
}
