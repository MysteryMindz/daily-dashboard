import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'access.dart';
import 'data/local_store.dart';
import 'services/sync_service.dart';
import 'state/app_controller.dart';
import 'theme/app_theme.dart';
import 'ui/shell.dart';

class DailyDashboardApp extends StatelessWidget {
  const DailyDashboardApp({super.key});
  @override
  Widget build(BuildContext context) => AccessGate(
    local: () => ProviderScope(
      key: const ValueKey('offline'),
      child: const _Workspace(),
    ),
    builder: (client, id) => ProviderScope(
      key: ValueKey(id),
      overrides: [
        appControllerProvider.overrideWith((ref) {
          final controller = AppController(
            LocalStore(owner: id),
            ref.read(notificationServiceProvider),
          );
          controller.configureSync(SupabaseSyncService(client, id));
          unawaited(controller.initialize());
          return controller;
        }),
      ],
      child: const _Workspace(),
    ),
  );
}

class _Workspace extends ConsumerWidget {
  const _Workspace();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(appControllerProvider);
    final themeMode = switch (controller.settings.themeMode) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    return MaterialApp(
      title: 'DailyDashboard',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      home: controller.loading
          ? const _LoadingScreen()
          : controller.error != null
          ? _ErrorScreen(message: controller.error!)
          : DailyDashboardShell(cloudReady: controller.cloudSignedIn),
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();
  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.auto_stories_rounded, size: 52),
          SizedBox(height: 18),
          Text('Opening DailyDashboard…'),
          SizedBox(height: 18),
          CircularProgressIndicator(),
        ],
      ),
    ),
  );
}

class _ErrorScreen extends StatelessWidget {
  const _ErrorScreen({required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.error_outline_rounded, size: 52),
            const SizedBox(height: 16),
            Text(
              'DailyDashboard could not open its local database',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    ),
  );
}
