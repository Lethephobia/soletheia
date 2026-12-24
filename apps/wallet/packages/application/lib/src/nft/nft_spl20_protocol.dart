import 'package:freezed_annotation/freezed_annotation.dart';

part 'nft_spl20_protocol.freezed.dart';

@Freezed(copyWith: false)
sealed class NftSpl20Protocol with _$NftSpl20Protocol {
  const factory NftSpl20Protocol(String value) = _NftSpl20Protocol;
}
