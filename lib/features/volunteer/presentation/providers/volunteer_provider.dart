import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sansaar_mobile/features/volunteer/data/volunteer_repository.dart';
import 'package:sansaar_mobile/features/volunteer/domain/models/volunteer_shift.dart';

final myShiftsProvider = FutureProvider<List<VolunteerShift>>(
  (ref) => ref.read(volunteerRepositoryProvider).listMyShifts(),
);

final eventCheckInStatsProvider = FutureProvider.family<CheckInStats, String>(
  (ref, eventId) => ref.read(volunteerRepositoryProvider).getEventStats(eventId),
);
