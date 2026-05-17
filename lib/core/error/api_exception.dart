/// Thrown when the API returns an error envelope or a network failure occurs.
class ApiException implements Exception {
  const ApiException(this.message, {this.code, this.statusCode});

  final String message;
  final String? code;
  final int? statusCode;

  @override
  String toString() => 'ApiException($statusCode, $code): $message';

  /// Extracts a user-readable message from the error.
  String get userMessage => message.isNotEmpty ? message : 'Something went wrong. Please try again.';
}
