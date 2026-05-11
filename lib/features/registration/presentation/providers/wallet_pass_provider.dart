import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/features/registration/data/registration_repository.dart';
import 'package:mobile/features/registration/domain/models/wallet_pass.dart';

/// Keyed by (registrationId, passType). Fetches on demand when the user taps
/// the wallet button on the QR screen; retried via ref.refresh on error.
final walletPassProvider =
    FutureProvider.family<
      WalletPass,
      ({String registrationId, String passType})
    >(
      (ref, args) => ref
          .read(registrationRepositoryProvider)
          .getWalletPass(
            registrationId: args.registrationId,
            passType: args.passType,
          ),
    );
