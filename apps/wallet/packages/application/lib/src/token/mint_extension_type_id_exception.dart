sealed class MintExtensionTypeIdException implements Exception {
  const MintExtensionTypeIdException();
}

final class MintExtensionTypeIdOutOfRange extends MintExtensionTypeIdException {
  const MintExtensionTypeIdOutOfRange(this.value);

  final int value;
}
