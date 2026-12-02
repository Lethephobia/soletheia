class JsonRpcProgramAccountReaderConfig {
  const JsonRpcProgramAccountReaderConfig({
    this.refreshInterval = const Duration(minutes: 5),
  });
  final Duration refreshInterval;
}
