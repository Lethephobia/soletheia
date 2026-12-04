import 'token_group_size.dart';

sealed class TokenGroupException implements Exception {
  const TokenGroupException();
}

final class TokenGroupSizeExceedsMaximum extends TokenGroupException {
  const TokenGroupSizeExceedsMaximum(this.size, this.maxSize);

  final TokenGroupSize size;
  final TokenGroupSize maxSize;
}
