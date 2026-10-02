import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'services/sync_service.dart';
import 'state/app_controller.dart';
import 'theme/app_theme.dart';
import 'ui/shell.dart';

class DaybookApp extends ConsumerStatefulWidget {
  const DaybookApp({super.key});

  @override
  ConsumerState<DaybookApp> createState() => _DaybookAppState();
}

class _DaybookAppState extends ConsumerState<DaybookApp> {
  bool _cloudInitialized = false;

  @override
  void initState() {
    super.initState();
    if (CloudConfig.configured) {
      Supabase.initialize(
        url: CloudConfig.url,
        publishableKey: CloudConfig.anonKey,
      ).then((_) {
        if (mounted) setState(() => _cloudInitialized = true);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(appControllerProvider);
    final themeMode = switch (controller.settings.themeMode) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    return MaterialApp(
      title: 'Daybook',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      home: controller.loading
          ? const _LoadingScreen()
          : controller.error != null
          ? _ErrorScreen(message: controller.error!)
          : DaybookShell(cloudReady: _cloudInitialized),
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
          Text('Opening your Daybook…'),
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
              'Daybook could not open its local database',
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
