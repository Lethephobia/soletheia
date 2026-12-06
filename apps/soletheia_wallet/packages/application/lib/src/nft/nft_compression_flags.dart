import 'package:freezed_annotation/freezed_annotation.dart';

part 'nft_compression_flags.freezed.dart';

@Freezed(copyWith: false)
sealed class NftCompressionFlags with _$NftCompressionFlags {
  const factory NftCompressionFlags(int value) = _NftCompressionFlags;
}
