import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'services/sync_service.dart';
import 'state/app_controller.dart';
import 'theme/app_theme.dart';
import 'ui/shell.dart';

class DailyDashboardApp extends ConsumerStatefulWidget {
  const DailyDashboardApp({super.key});

  @override
  ConsumerState<DailyDashboardApp> createState() => _DailyDashboardAppState();
}

class _DailyDashboardAppState extends ConsumerState<DailyDashboardApp>
    with WidgetsBindingObserver {
  bool _cloudInitialized = false;
  StreamSubscription<AuthState>? _authSubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (CloudConfig.configured) unawaited(_initializeCloud());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(ref.read(appControllerProvider).syncNow());
    }
  }

  Future<void> _initializeCloud() async {
    try {
      await Supabase.initialize(
        url: CloudConfig.url,
        publishableKey: CloudConfig.publishableKey,
      );
      final client = Supabase.instance.client;
      ref
          .read(appControllerProvider)
          .configureSync(SupabaseSyncService(client));
      _authSubscription = client.auth.onAuthStateChange.listen((_) {
        ref.read(appControllerProvider).cloudSessionChanged();
      });
      if (mounted) setState(() => _cloudInitialized = true);
    } catch (_) {
      if (mounted) setState(() => _cloudInitialized = false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _authSubscription?.cancel();
    super.dispose();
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
      title: 'DailyDashboard',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      home: controller.loading
          ? const _LoadingScreen()
          : controller.error != null
          ? _ErrorScreen(message: controller.error!)
          : DailyDashboardShell(cloudReady: _cloudInitialized),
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
