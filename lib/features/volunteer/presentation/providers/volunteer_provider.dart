import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/features/volunteer/data/volunteer_repository.dart';
import 'package:mobile/features/volunteer/domain/models/volunteer_application.dart';
import 'package:mobile/features/volunteer/domain/models/volunteer_shift.dart';

/// All assigned shifts for the authenticated volunteer.
final myShiftsProvider = FutureProvider<List<VolunteerShift>>(
  (ref) => ref.watch(volunteerRepositoryProvider).listMyShifts(),
);

/// Live check-in stats for a specific event.
final eventCheckInStatsProvider = FutureProvider.family<CheckInStats, String>(
  (ref, eventId) =>
      ref.watch(volunteerRepositoryProvider).getEventStats(eventId),
);

/// All applications for a specific volunteer role (for coordinators/admins).
final roleApplicationsProvider =
    FutureProvider.family<List<VolunteerApplication>, String>(
  (ref, roleId) =>
      ref.watch(volunteerRepositoryProvider).listRoleApplications(roleId),
);
