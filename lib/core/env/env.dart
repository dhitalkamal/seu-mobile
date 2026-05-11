import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Access typed environment variables.
/// Resolution order: --dart-define (compile-time) > .env > fallback.
class Env {
  static const _defineApiBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get apiBaseUrl =>
      _defineApiBaseUrl.isNotEmpty
          ? _defineApiBaseUrl
          : dotenv.env['API_BASE_URL'] ?? 'http://localhost';

  static String get googleClientId => dotenv.env['GOOGLE_CLIENT_ID'] ?? '';
}
