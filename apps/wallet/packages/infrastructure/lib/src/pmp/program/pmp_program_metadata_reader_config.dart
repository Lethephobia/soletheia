class PmpProgramMetadataReaderConfig {
  const PmpProgramMetadataReaderConfig({
    this.refreshInterval = const Duration(minutes: 5),
    this.httpTimeout = const Duration(seconds: 10),
  });

  final Duration refreshInterval;
  final Duration httpTimeout;
}
