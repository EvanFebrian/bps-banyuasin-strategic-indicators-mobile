import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/config/app_config.dart';
import 'core/di/injection.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/display_preference_cubit.dart';
import 'core/theme/theme_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const SiBanyuasinApp());
}

class SiBanyuasinApp extends StatefulWidget {
  const SiBanyuasinApp({super.key});

  @override
  State<SiBanyuasinApp> createState() => _SiBanyuasinAppState();
}

class _SiBanyuasinAppState extends State<SiBanyuasinApp> {
  late final GoRouter _router = createAppRouter();
  late final ThemeCubit _themeCubit =
      sl.isRegistered<ThemeCubit>() ? sl<ThemeCubit>() : ThemeCubit();
  late final bool _ownsThemeCubit = !sl.isRegistered<ThemeCubit>();

  late final DisplayPreferenceCubit _displayPrefCubit =
      sl.isRegistered<DisplayPreferenceCubit>()
          ? sl<DisplayPreferenceCubit>()
          : DisplayPreferenceCubit();
  late final bool _ownsDisplayPrefCubit =
      !sl.isRegistered<DisplayPreferenceCubit>();

  @override
  void dispose() {
    _router.dispose();
    if (_ownsThemeCubit) {
      _themeCubit.close();
    }
    if (_ownsDisplayPrefCubit) {
      _displayPrefCubit.close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>.value(value: _themeCubit),
        BlocProvider<DisplayPreferenceCubit>.value(value: _displayPrefCubit),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return BlocBuilder<DisplayPreferenceCubit, bool>(
            builder: (context, useSolidSurface) {
              return MaterialApp.router(
                title: '${AppConfig.appName} — ${AppConfig.appSubtitle}',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.light,
                darkTheme: AppTheme.dark,
                themeMode: themeMode,
                routerConfig: _router,
                builder: (context, child) {
                  return VisualStyleScope(
                    useSolidSurface: useSolidSurface,
                    child: child ?? const SizedBox.shrink(),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
