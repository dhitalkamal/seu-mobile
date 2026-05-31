import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Access typed environment variables.
/// Resolution order: --dart-define (compile-time) > .env > auto-detect.
class Env {
  static const _defineApiBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get apiBaseUrl {
    // 1. compile-time override wins
    if (_defineApiBaseUrl.isNotEmpty) return _defineApiBaseUrl;

    // 2. .env file value
    final envVal = dotenv.env['API_BASE_URL'];
    if (envVal != null && envVal.isNotEmpty) return envVal;

    // 3. auto-detect based on platform
    return _autoDetectBaseUrl();
  }

  /// auto-detect the right localhost address per platform
  static String _autoDetectBaseUrl() {
    if (kIsWeb) return '';

    // android emulator uses 10.0.2.2 to reach host machine
    if (Platform.isAndroid) return 'http://10.0.2.2';

    // ios simulator and macos use localhost directly
    return 'http://localhost';
  }

  static String get googleClientId => dotenv.env['GOOGLE_CLIENT_ID'] ?? '';
}
