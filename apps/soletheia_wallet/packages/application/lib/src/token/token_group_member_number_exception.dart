sealed class TokenGroupMemberNumberException implements Exception {
  const TokenGroupMemberNumberException();
}

final class TokenGroupMemberNumberOutOfRange
    extends TokenGroupMemberNumberException {
  const TokenGroupMemberNumberOutOfRange(this.value);

  final BigInt value;
}
