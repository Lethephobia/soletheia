import 'package:freezed_annotation/freezed_annotation.dart';

import '../token/token_file_mime_type.dart';
import '../token/token_file_uri.dart';

part 'nft_file.freezed.dart';

@Freezed(copyWith: false)
sealed class NftFile with _$NftFile {
  const factory NftFile({
    TokenFileUri? uri,
    TokenFileMimeType? mime,
    TokenFileUri? cdnUri,
  }) = _NftFile;
}
