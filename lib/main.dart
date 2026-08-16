import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/config/env_config.dart';
import 'core/error/error_handler.dart';
import 'core/logging/app_logger.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    // Initialize environment configuration
    await EnvConfig.init();

    // Initialize logger and global error handling
    final logger = AppLogger();
    ErrorHandler(logger).initialize();

    logger.info(
      'Starting AgriVerse AI in ${EnvConfig.environment.name} mode',
      {
        'envFile': EnvConfig.activeEnvFile,
        'mockServices': EnvConfig.useMockServices,
      },
    );

    runApp(
      ProviderScope(
        observers: [RiverpodLogObserver(logger.talker)],
        overrides: [
          loggerProvider.overrideWithValue(logger),
        ],
        child: const MainApp(),
      ),
    );
  }, (error, stack) {
    // Catch errors outside the Flutter zone
    final logger = AppLogger();
    logger.critical('Uncaught zone error', error, stack);
  });
}

class MainApp extends ConsumerWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'AgriVerse AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}
