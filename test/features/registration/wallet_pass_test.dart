import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/registration/domain/models/wallet_pass.dart';

void main() {
  group('WalletPass.fromJson', () {
    test('parses apple pass correctly', () {
      final json = {
        'pass_type': 'apple',
        'payload': '{"type":"apple","stub":true}',
        'registration_id': 'reg-uuid-123',
      };

      final pass = WalletPass.fromJson(json);

      expect(pass.passType, 'apple');
      expect(pass.payload, '{"type":"apple","stub":true}');
      expect(pass.registrationId, 'reg-uuid-123');
    });

    test('parses google pass correctly', () {
      final json = {
        'pass_type': 'google',
        'payload': '{"type":"google","stub":true}',
        'registration_id': 'reg-uuid-456',
      };

      final pass = WalletPass.fromJson(json);

      expect(pass.passType, 'google');
      expect(pass.registrationId, 'reg-uuid-456');
    });

    test('preserves payload string verbatim', () {
      const raw = '{"complex":"json","nested":{"key":"val"}}';

      final pass = WalletPass.fromJson({
        'pass_type': 'apple',
        'payload': raw,
        'registration_id': 'x',
      });

      expect(pass.payload, raw);
    });

    test('isApple returns true only for apple pass_type', () {
      final apple = WalletPass.fromJson({
        'pass_type': 'apple',
        'payload': '{}',
        'registration_id': 'x',
      });
      final google = WalletPass.fromJson({
        'pass_type': 'google',
        'payload': '{}',
        'registration_id': 'x',
      });

      expect(apple.isApple, isTrue);
      expect(google.isApple, isFalse);
    });
  });
}
