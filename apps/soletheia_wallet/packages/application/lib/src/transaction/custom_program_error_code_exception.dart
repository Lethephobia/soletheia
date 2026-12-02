sealed class CustomProgramErrorCodeException implements Exception {
  const CustomProgramErrorCodeException();
}

final class CustomProgramErrorCodeOutOfRange
    extends CustomProgramErrorCodeException {
  const CustomProgramErrorCodeOutOfRange(this.value);

  final int value;
}
