import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Access typed environment variables from the .env file.
class Env {
  static String get apiBaseUrl => dotenv.env['API_BASE_URL'] ?? 'http://10.0.2.2';
  static String get googleClientId => dotenv.env['GOOGLE_CLIENT_ID'] ?? '';
}
