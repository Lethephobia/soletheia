import 'package:freezed_annotation/freezed_annotation.dart';

part 'nft_print_supply.freezed.dart';

@Freezed(copyWith: false)
sealed class NftPrintSupply with _$NftPrintSupply {
  const factory NftPrintSupply(int value) = _NftPrintSupply;
}
