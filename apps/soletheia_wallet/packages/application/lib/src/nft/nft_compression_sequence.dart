import 'package:freezed_annotation/freezed_annotation.dart';

part 'nft_compression_sequence.freezed.dart';

@Freezed(copyWith: false)
sealed class NftCompressionSequence with _$NftCompressionSequence {
  const factory NftCompressionSequence(int value) = _NftCompressionSequence;
}
