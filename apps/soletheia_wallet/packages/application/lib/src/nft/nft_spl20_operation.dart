import 'package:freezed_annotation/freezed_annotation.dart';

part 'nft_spl20_operation.freezed.dart';

@Freezed(copyWith: false)
sealed class NftSpl20Operation with _$NftSpl20Operation {
  const factory NftSpl20Operation(String value) = _NftSpl20Operation;
}
