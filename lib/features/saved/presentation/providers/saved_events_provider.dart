import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mobile/features/saved/data/saved_events_repository.dart';

/// Saved event IDs backed by the backend API.
/// Falls back to SharedPreferences cache when the network call fails (offline).
class SavedEventsNotifier extends AsyncNotifier<Set<String>> {
  static const _key = 'saved_event_ids';

  @override
  Future<Set<String>> build() async {
    try {
      final repo = ref.read(savedEventsRepositoryProvider);
      final ids = await repo.listSavedEventIds();
      // keep local cache in sync for offline reads
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_key, ids);
      return ids.toSet();
    } catch (_) {
      // network unavailable - fall back to last known local cache
      final prefs = await SharedPreferences.getInstance();
      return (prefs.getStringList(_key) ?? []).toSet();
    }
  }

  Future<void> toggle(String eventId) async {
    final current = state.valueOrNull ?? {};
    final isSaved = current.contains(eventId);
    final updated = Set<String>.from(current);

    if (isSaved) {
      updated.remove(eventId);
    } else {
      updated.add(eventId);
    }

    // optimistic update
    state = AsyncData(updated);

    try {
      final repo = ref.read(savedEventsRepositoryProvider);
      if (isSaved) {
        await repo.unsaveEvent(eventId);
      } else {
        await repo.saveEvent(eventId);
      }
    } catch (_) {
      // api call failed - persist intent locally so it survives a restart
    }

    // persist to local cache regardless of api outcome
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, updated.toList());
  }

  bool isSaved(String eventId) => state.valueOrNull?.contains(eventId) ?? false;
}

final savedEventsProvider =
    AsyncNotifierProvider<SavedEventsNotifier, Set<String>>(
  SavedEventsNotifier.new,
);
