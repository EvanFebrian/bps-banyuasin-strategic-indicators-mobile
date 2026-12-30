import 'package:bps_banyuasin_mobile/core/storage/local_cache_service.dart';
import 'package:bps_banyuasin_mobile/core/theme/theme_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('defaults to ThemeMode.system when no preference is stored', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final cubit = ThemeCubit(cacheService: LocalCacheService(prefs));

    expect(cubit.state, ThemeMode.system);
    await cubit.close();
  });

  test('persists and restores ThemeMode.dark via LocalCacheService', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final cache = LocalCacheService(prefs);

    final cubit = ThemeCubit(cacheService: cache);
    await cubit.setThemeMode(ThemeMode.dark);
    expect(cubit.state, ThemeMode.dark);
    expect(cache.getThemeMode(), 'dark');
    await cubit.close();

    final restored = ThemeCubit(cacheService: cache);
    expect(restored.state, ThemeMode.dark);
    await restored.close();
  });

  test('switches to ThemeMode.light and persists value', () async {
    SharedPreferences.setMockInitialValues({'app_theme_mode': 'dark'});
    final prefs = await SharedPreferences.getInstance();
    final cache = LocalCacheService(prefs);

    final cubit = ThemeCubit(cacheService: cache);
    expect(cubit.state, ThemeMode.dark);

    await cubit.setThemeMode(ThemeMode.light);
    expect(cubit.state, ThemeMode.light);
    expect(cache.getThemeMode(), 'light');
    await cubit.close();
  });
}
