import 'package:freezed_annotation/freezed_annotation.dart';

part 'nft_inscription_order.freezed.dart';

@Freezed(copyWith: false)
sealed class NftInscriptionOrder with _$NftInscriptionOrder {
  const factory NftInscriptionOrder(int value) = _NftInscriptionOrder;
}
