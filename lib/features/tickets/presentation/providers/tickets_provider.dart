import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/features/events/data/events_repository.dart';
import 'package:mobile/features/registration/presentation/providers/registration_provider.dart';
import 'package:mobile/features/tickets/domain/models/ticket.dart';

/// Provides enriched tickets (registration + event data) for the tickets screen.
/// Fetches event details for each registration to populate real titles, dates, locations.
final ticketsProvider = FutureProvider<List<Ticket>>((ref) async {
  final registrations = await ref.watch(myRegistrationsProvider.future);
  final eventsRepo = ref.read(eventsRepositoryProvider);

  // Collect unique event IDs and fetch them in parallel
  final uniqueEventIds = registrations.map((r) => r.eventId).toSet();
  final eventFutures = uniqueEventIds.map((id) => eventsRepo.getEvent(id));
  final events = await Future.wait(eventFutures);
  final eventMap = {for (final e in events) e.id: e};

  return registrations
      .where((r) => eventMap.containsKey(r.eventId))
      .map((r) => Ticket(registration: r, event: eventMap[r.eventId]!))
      .toList();
});
