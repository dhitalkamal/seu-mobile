import 'package:local_auth/local_auth.dart';

/// Port for device biometric authentication.
///
/// Implemented by [BiometricService] in production and a fake in tests.
abstract class IBiometricService {
  /// Returns true if the device supports biometrics and has enrolled credentials.
  Future<bool> isAvailable();

  /// Prompts the user for a biometric check. Returns true on success.
  Future<bool> authenticate();
}

class BiometricService implements IBiometricService {
  BiometricService() : _auth = LocalAuthentication();
  final LocalAuthentication _auth;

  @override
  Future<bool> isAvailable() async {
    final supported = await _auth.isDeviceSupported();
    if (!supported) return false;
    return _auth.canCheckBiometrics;
  }

  @override
  Future<bool> authenticate() async {
    try {
      return await _auth.authenticate(
        localizedReason: 'Use biometrics to sign in to Sansaar',
        options: const AuthenticationOptions(biometricOnly: true),
      );
    } catch (_) {
      return false;
    }
  }
}
