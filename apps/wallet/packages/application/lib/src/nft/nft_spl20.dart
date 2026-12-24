import 'package:freezed_annotation/freezed_annotation.dart';

import 'nft_spl20_amount.dart';
import 'nft_spl20_operation.dart';
import 'nft_spl20_protocol.dart';
import 'nft_spl20_ticker.dart';

part 'nft_spl20.freezed.dart';

@Freezed(copyWith: false)
sealed class NftSpl20 with _$NftSpl20 {
  const factory NftSpl20({
    NftSpl20Protocol? p,
    NftSpl20Operation? op,
    NftSpl20Ticker? tick,
    NftSpl20Amount? amt,
  }) = _NftSpl20;
}
