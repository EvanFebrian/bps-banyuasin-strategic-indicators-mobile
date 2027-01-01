import 'package:bps_banyuasin_mobile/core/storage/local_cache_service.dart';
import 'package:bps_banyuasin_mobile/core/theme/display_preference_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('defaults to false (liquid glass enabled) when no preference stored',
      () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final cubit = DisplayPreferenceCubit(cacheService: LocalCacheService(prefs));

    expect(cubit.state, isFalse);
    await cubit.close();
  });

  test('persists and restores solid surface mode via LocalCacheService',
      () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final cache = LocalCacheService(prefs);

    final cubit = DisplayPreferenceCubit(cacheService: cache);
    await cubit.setSolidMode(true);
    expect(cubit.state, isTrue);
    expect(cache.getSolidSurfaceMode(), isTrue);
    await cubit.close();

    final restored = DisplayPreferenceCubit(cacheService: cache);
    expect(restored.state, isTrue);
    await restored.close();
  });

  test('switches back from solid surface mode to liquid glass', () async {
    SharedPreferences.setMockInitialValues({'app_solid_surface_mode': true});
    final prefs = await SharedPreferences.getInstance();
    final cache = LocalCacheService(prefs);

    final cubit = DisplayPreferenceCubit(cacheService: cache);
    expect(cubit.state, isTrue);

    await cubit.setSolidMode(false);
    expect(cubit.state, isFalse);
    expect(cache.getSolidSurfaceMode(), isFalse);
    await cubit.close();
  });
}
