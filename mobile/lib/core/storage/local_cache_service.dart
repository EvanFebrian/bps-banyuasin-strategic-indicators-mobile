import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class CachedPayload {
  const CachedPayload({
    required this.data,
    required this.savedAt,
  });

  final dynamic data;
  final DateTime savedAt;
}

class LocalCacheService {
  LocalCacheService(this._prefs);

  final SharedPreferences _prefs;

  static const String _cachePrefix = 'cache_';
  static const String _bookmarksKey = 'bookmarked_tables';
  static const String _ticketHistoryKey = 'recent_service_tickets';
  static const String _themeModeKey = 'app_theme_mode';
  static const String _solidSurfaceModeKey = 'app_solid_surface_mode';

  Future<void> saveJson(String key, dynamic data) async {
    final payload = jsonEncode({
      'saved_at': DateTime.now().toIso8601String(),
      'data': data,
    });
    await _prefs.setString('$_cachePrefix$key', payload);
  }

  CachedPayload? readJson(String key) {
    final raw = _prefs.getString('$_cachePrefix$key');
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final savedAt = DateTime.tryParse(decoded['saved_at'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0);
      return CachedPayload(data: decoded['data'], savedAt: savedAt);
    } catch (_) {
      return null;
    }
  }

  Set<String> getBookmarks() {
    final list = _prefs.getStringList(_bookmarksKey) ?? const <String>[];
    return list.toSet();
  }

  bool isSavedBookmark(String tableId) {
    return getBookmarks().contains(tableId);
  }

  Future<bool> toggleBookmark(String tableId) async {
    final bookmarks = getBookmarks();
    final bool isNowSaved;
    if (bookmarks.contains(tableId)) {
      bookmarks.remove(tableId);
      isNowSaved = false;
    } else {
      bookmarks.add(tableId);
      isNowSaved = true;
    }
    await _prefs.setStringList(_bookmarksKey, bookmarks.toList()..sort());
    return isNowSaved;
  }

  List<String> getRecentTickets() {
    return List<String>.from(
      _prefs.getStringList(_ticketHistoryKey) ?? const <String>[],
    );
  }

  Future<List<String>> saveRecentTicket(String ticketCode) async {
    final normalized = ticketCode.trim().toUpperCase();
    if (normalized.isEmpty) {
      return getRecentTickets();
    }
    final updated = getRecentTickets()
      ..removeWhere((code) => code == normalized)
      ..insert(0, normalized);
    final trimmed = updated.take(10).toList();
    await _prefs.setStringList(_ticketHistoryKey, trimmed);
    return trimmed;
  }

  String getThemeMode() {
    return _prefs.getString(_themeModeKey) ?? 'system';
  }

  Future<void> saveThemeMode(String mode) async {
    await _prefs.setString(_themeModeKey, mode);
  }

  bool getSolidSurfaceMode() {
    return _prefs.getBool(_solidSurfaceModeKey) ?? false;
  }

  Future<void> saveSolidSurfaceMode(bool enabled) async {
    await _prefs.setBool(_solidSurfaceModeKey, enabled);
  }
}
