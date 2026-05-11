import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists recent search queries in SharedPreferences.
class SearchHistoryService {
  static const _key = 'recent_searches';
  static const _maxItems = 8;

  Future<List<String>> getRecent() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key) ?? [];
  }

  Future<void> addQuery(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getStringList(_key) ?? [];
    current.remove(trimmed);
    current.insert(0, trimmed);
    if (current.length > _maxItems) current.removeRange(_maxItems, current.length);
    await prefs.setStringList(_key, current);
  }

  Future<void> removeQuery(String query) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getStringList(_key) ?? [];
    current.remove(query);
    await prefs.setStringList(_key, current);
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}

final searchHistoryProvider = Provider<SearchHistoryService>((_) => SearchHistoryService());
