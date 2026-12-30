import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../storage/local_cache_service.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit({LocalCacheService? cacheService})
      : _cacheService = cacheService,
        super(_parseThemeMode(cacheService?.getThemeMode()));

  final LocalCacheService? _cacheService;

  static ThemeMode _parseThemeMode(String? raw) {
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  static String _serializeThemeMode(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _cacheService?.saveThemeMode(_serializeThemeMode(mode));
    emit(mode);
  }
}
