import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sansaar_mobile/features/registration/data/registration_repository.dart';
import 'package:sansaar_mobile/features/registration/domain/models/registration.dart';

/// Provides the authenticated user's registrations.
final myRegistrationsProvider = FutureProvider<List<Registration>>((ref) {
  return ref.read(registrationRepositoryProvider).listMine();
});
