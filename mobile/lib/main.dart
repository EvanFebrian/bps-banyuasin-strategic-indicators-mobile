import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'core/config/app_config.dart';
import 'core/di/injection.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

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

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: '${AppConfig.appName} — ${AppConfig.appSubtitle}',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: _router,
    );
  }
}
