import 'package:freezed_annotation/freezed_annotation.dart';

part 'mpl_core_asset_sequence.freezed.dart';

@Freezed(copyWith: false)
sealed class MplCoreAssetSequence with _$MplCoreAssetSequence {
  const factory MplCoreAssetSequence(BigInt value) = _MplCoreAssetSequence;
}
