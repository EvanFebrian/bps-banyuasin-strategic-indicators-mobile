import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../storage/local_cache_service.dart';

/// Mengelola preferensi tampilan solid (cadangan untuk ponsel spesifikasi rendah).
/// `false` = efek liquid glass aktif, `true` = tampilan solid hemat performa.
class DisplayPreferenceCubit extends Cubit<bool> {
  DisplayPreferenceCubit({LocalCacheService? cacheService})
      : _cacheService = cacheService,
        super(cacheService?.getSolidSurfaceMode() ?? false);

  final LocalCacheService? _cacheService;

  Future<void> setSolidMode(bool enabled) async {
    await _cacheService?.saveSolidSurfaceMode(enabled);
    emit(enabled);
  }
}

/// Menyediakan status mode solid ke seluruh widget di bawahnya tanpa error
/// jika dipakai pada pengujian widget terisolasi.
class VisualStyleScope extends InheritedWidget {
  const VisualStyleScope({
    super.key,
    required this.useSolidSurface,
    required super.child,
  });

  final bool useSolidSurface;

  static bool useSolidOf(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<VisualStyleScope>();
    return scope?.useSolidSurface ?? false;
  }

  @override
  bool updateShouldNotify(VisualStyleScope oldWidget) {
    return oldWidget.useSolidSurface != useSolidSurface;
  }
}
