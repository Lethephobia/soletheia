sealed class MetadataAddressDeriverException implements Exception {
  const MetadataAddressDeriverException();
}

final class MetadataProgramAddressNotFound
    extends MetadataAddressDeriverException {
  const MetadataProgramAddressNotFound();
}

final class InvalidAnchorIdlOwner extends MetadataAddressDeriverException {
  const InvalidAnchorIdlOwner();
}
