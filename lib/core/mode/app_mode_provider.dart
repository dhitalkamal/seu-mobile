import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:shared_preferences/shared_preferences.dart";

enum AppMode { attendee, volunteer }

const _kAppModeKey = "app_mode";

/// Persists the user's chosen mode to SharedPreferences.
/// Reads the saved value on cold start; defaults to attendee.
class AppModeNotifier extends AsyncNotifier<AppMode> {
  @override
  Future<AppMode> build() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kAppModeKey);
    if (raw == AppMode.volunteer.name) return AppMode.volunteer;
    return AppMode.attendee;
  }

  /// Updates the active mode and persists it immediately.
  Future<void> setMode(AppMode mode) async {
    state = AsyncData(mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kAppModeKey, mode.name);
  }
}

final appModeProvider =
    AsyncNotifierProvider<AppModeNotifier, AppMode>(AppModeNotifier.new);
