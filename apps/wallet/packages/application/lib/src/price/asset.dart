import 'package:freezed_annotation/freezed_annotation.dart';

import '../token/mint_account_address.dart';

part 'asset.freezed.dart';

@Freezed(copyWith: false)
sealed class Asset with _$Asset {
  const factory Asset.sol() = SolAsset;

  const factory Asset.token(MintAccountAddress mint) = TokenAsset;
}
