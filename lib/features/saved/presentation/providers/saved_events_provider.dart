import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local saved-event IDs, persisted in SharedPreferences until a backend
/// bookmarks endpoint is available.
class SavedEventsNotifier extends AsyncNotifier<Set<String>> {
  static const _key = 'saved_event_ids';

  @override
  Future<Set<String>> build() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_key) ?? []).toSet();
  }

  Future<void> toggle(String eventId) async {
    final current = state.valueOrNull ?? {};
    final updated = Set<String>.from(current);
    if (updated.contains(eventId)) {
      updated.remove(eventId);
    } else {
      updated.add(eventId);
    }
    state = AsyncData(updated);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, updated.toList());
  }

  bool isSaved(String eventId) => state.valueOrNull?.contains(eventId) ?? false;
}

final savedEventsProvider =
    AsyncNotifierProvider<SavedEventsNotifier, Set<String>>(
  SavedEventsNotifier.new,
);
