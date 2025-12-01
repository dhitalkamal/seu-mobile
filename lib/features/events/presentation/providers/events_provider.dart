import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sansaar_mobile/features/events/data/events_repository.dart';
import 'package:sansaar_mobile/features/events/domain/models/event.dart';

/// Paginated public event feed with optional search and free-only filter.
final publicEventsProvider = FutureProvider.family<List<Event>, ({String? search, bool? isFree})>(
  (ref, params) => ref
      .read(eventsRepositoryProvider)
      .listPublicEvents(search: params.search, isFree: params.isFree),
);

/// Single event detail by ID.
final eventDetailProvider = FutureProvider.family<Event, String>(
  (ref, id) => ref.read(eventsRepositoryProvider).getEvent(id),
);

/// The authenticated organiser's own events.
final myEventsProvider = FutureProvider<List<Event>>(
  (ref) => ref.read(eventsRepositoryProvider).listMyEvents(),
);
