sealed class AssetPriceReaderException implements Exception {
  const AssetPriceReaderException();
}

final class AssetPriceReadFailed extends AssetPriceReaderException {
  const AssetPriceReadFailed(this.cause);

  final Exception cause;
}
