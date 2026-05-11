/// Thrown when the API returns an error envelope or a network failure occurs.
class ApiException implements Exception {
  const ApiException(this.message, {this.code, this.statusCode});

  final String message;
  final String? code;
  final int? statusCode;

  @override
  String toString() => userMessage;

  /// Extracts a user-readable message from the error.
  String get userMessage {
    // If the API returned a real message, use it directly.
    if (message.isNotEmpty) return message;
    // Otherwise generate a friendly message from the HTTP status code.
    return _friendlyForStatus(statusCode);
  }

  static String _friendlyForStatus(int? status) {
    if (status == null) return 'Something went wrong. Please try again.';
    if (status >= 500 && status < 600) {
      return 'Server is temporarily unavailable. Please try again shortly.';
    }
    return switch (status) {
      400 => 'Invalid request. Please check your input.',
      401 => 'Session expired. Please sign in again.',
      403 => 'You don\'t have permission for this action.',
      404 => 'The requested resource was not found.',
      408 => 'Request timed out. Please try again.',
      409 => 'This action conflicts with existing data.',
      422 => 'Please check your input and try again.',
      429 => 'Too many requests. Please wait a moment.',
      _ => 'Something went wrong. Please try again.',
    };
  }
}
