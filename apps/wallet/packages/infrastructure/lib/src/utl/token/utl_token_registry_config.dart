class UtlTokenRegistryConfig {
  UtlTokenRegistryConfig({
    Uri? endpoint,
    this.timeout = const Duration(seconds: 10),
  }) : endpoint =
           endpoint ?? Uri.https('token-list-api.solana.cloud', '/v1/mints');

  final Uri endpoint;
  final Duration timeout;
}
