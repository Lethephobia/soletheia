import 'package:application/token.dart';
import 'package:flutter/painting.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'token_image.dart';

part 'token_avatar_view_model.g.dart';

@riverpod
ImageProvider? tokenAvatarViewModel(
  Ref ref,
  TokenImageUri uri, {
  required int cacheWidth,
}) {
  final image = ref.watch(tokenImageProvider(uri)).asData?.value;
  if (image == null) return null;
  return ResizeImage.resizeIfNeeded(cacheWidth, null, image);
}
