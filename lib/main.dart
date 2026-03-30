import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workmanager/workmanager.dart';

import 'core/design/brut_theme.dart';
import 'data/local/hive_service.dart';
import 'data/repositories/profile_repository.dart';
import 'presentation/app_router.dart';
import 'core/services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive + open boxes
  await HiveService.init();

  // Initialize Workmanager for background slang
  await Workmanager().initialize(
    callbackDispatcher,
  );

  // Ensure profile exists (first launch)
  await ProfileRepository().ensureProfileExists();

  runApp(
    const ProviderScope(
      child: ArcApp(),
    ),
  );
}

class ArcApp extends StatelessWidget {
  const ArcApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'ARC — Task Manager',
      theme: BrutTheme.lightTheme,
      routerConfig: appRouter,
    );
  }
}
