import 'package:freezed_annotation/freezed_annotation.dart';

import '../token/mint_account_address.dart';
import 'nft_edition_nonce.dart';
import 'nft_edition_number.dart';
import 'nft_print_supply.dart';

part 'nft_supply.freezed.dart';

@Freezed(copyWith: false)
sealed class NftSupply with _$NftSupply {
  const factory NftSupply({
    NftPrintSupply? printMaxSupply,
    NftPrintSupply? printCurrentSupply,
    NftEditionNonce? editionNonce,
    NftEditionNumber? editionNumber,
    MintAccountAddress? masterEditionMint,
  }) = _NftSupply;
}
