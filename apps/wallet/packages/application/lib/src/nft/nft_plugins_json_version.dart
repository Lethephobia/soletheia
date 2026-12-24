import 'package:freezed_annotation/freezed_annotation.dart';

part 'nft_plugins_json_version.freezed.dart';

@Freezed(copyWith: false)
sealed class NftPluginsJsonVersion with _$NftPluginsJsonVersion {
  const factory NftPluginsJsonVersion(int value) = _NftPluginsJsonVersion;
}
