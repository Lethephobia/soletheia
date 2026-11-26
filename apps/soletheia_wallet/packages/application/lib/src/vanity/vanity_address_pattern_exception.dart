sealed class VanityAddressPatternException implements Exception {
  const VanityAddressPatternException();
}

final class EmptyVanityAddressPattern extends VanityAddressPatternException {
  const EmptyVanityAddressPattern();
}

final class InvalidVanityAddressCharacters
    extends VanityAddressPatternException {
  const InvalidVanityAddressCharacters(this.value);

  final String value;
}

final class VanityAddressPartTooLong extends VanityAddressPatternException {
  const VanityAddressPartTooLong(this.value);

  final String value;
}
