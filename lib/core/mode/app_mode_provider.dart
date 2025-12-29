import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppMode { attendee, volunteer }

/// Persists the user's chosen mode across the session.
final appModeProvider = StateProvider<AppMode>((ref) => AppMode.attendee);
