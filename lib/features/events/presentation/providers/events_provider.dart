import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:mobile/features/events/data/events_repository.dart";
import "package:mobile/features/events/domain/models/event.dart";

/// Paginated public event feed with optional search, free-only, online-only, and organiser filters.
final publicEventsProvider = FutureProvider.family<List<Event>, ({String? search, bool? isFree, bool? isOnline, String? organiserId})>(
  (ref, params) => ref
      .read(eventsRepositoryProvider)
      .listPublicEvents(
        search: params.search,
        isFree: params.isFree,
        isOnline: params.isOnline,
        organiserId: params.organiserId,
      ),
);

/// Single event detail by ID.
final eventDetailProvider = FutureProvider.family<Event, String>(
  (ref, id) => ref.read(eventsRepositoryProvider).getEvent(id),
);

/// The authenticated organiser's own events.
final myEventsProvider = FutureProvider<List<Event>>(
  (ref) => ref.read(eventsRepositoryProvider).listMyEvents(),
);
