import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/auth/biometric_service.dart';
import 'package:mobile/core/auth/token_storage.dart';

final biometricServiceProvider = Provider<IBiometricService>(
  (_) => BiometricService(),
);

/// True when the device has enrolled biometrics AND a stored access token
/// exists, meaning the user can skip the password form.
final biometricAvailableProvider = FutureProvider<bool>((ref) async {
  final svc = ref.read(biometricServiceProvider);
  final hasToken = await TokenStorage.getAccessToken() != null;
  if (!hasToken) return false;
  return svc.isAvailable();
});
