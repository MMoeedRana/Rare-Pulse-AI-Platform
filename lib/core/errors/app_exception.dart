/// Domain-level error with a user-friendly message.
class AppException implements Exception {
  const AppException(this.message);
  final String message;

  @override
  String toString() => message;
}

String errorMessage(Object e) =>
    e is AppException ? e.message : 'Something went wrong. Please try again.';
