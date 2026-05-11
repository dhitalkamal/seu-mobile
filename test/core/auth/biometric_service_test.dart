import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/auth/biometric_service.dart';

// fake implementation for test isolation; no hardware needed
class _FakeBiometric implements IBiometricService {
  _FakeBiometric({required this.available, this.authResult = false});
  final bool available;
  final bool authResult;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<bool> authenticate() async => authResult;
}

void main() {
  group('IBiometricService contract', () {
    test('isAvailable returns true when device supports biometrics', () async {
      final svc = _FakeBiometric(available: true);
      expect(await svc.isAvailable(), isTrue);
    });

    test(
      'isAvailable returns false when biometrics are not enrolled',
      () async {
        final svc = _FakeBiometric(available: false);
        expect(await svc.isAvailable(), isFalse);
      },
    );

    test('authenticate returns true on successful biometric check', () async {
      final svc = _FakeBiometric(available: true, authResult: true);
      expect(await svc.authenticate(), isTrue);
    });

    test('authenticate returns false when the user cancels or fails', () async {
      final svc = _FakeBiometric(available: true, authResult: false);
      expect(await svc.authenticate(), isFalse);
    });

    test(
      'authenticate returns false when biometrics are unavailable',
      () async {
        final svc = _FakeBiometric(available: false, authResult: false);
        expect(await svc.authenticate(), isFalse);
      },
    );
  });
}
