import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'services/sync_service.dart';
import 'theme/app_theme.dart';

class AccessGate extends StatefulWidget {
  const AccessGate({super.key, required this.builder, this.local});
  final Widget Function()? local;
  bool get personal => local != null;
  final Widget Function(SupabaseClient, String) builder;
  @override
  State<AccessGate> createState() => _AccessGateState();
}

class _AccessGateState extends State<AccessGate> with WidgetsBindingObserver {
  SupabaseClient? client;
  StreamSubscription<AuthState>? subscription;
  Timer? timer;
  bool offline = false;
  String? approved;
  String status = 'Checking access…';
  int generation = 0;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    start();
  }

  Future<void> start() async {
    try {
      if (!CloudConfig.configured) throw StateError('configuration');
      await Supabase.initialize(
        url: CloudConfig.url,
        publishableKey: CloudConfig.publishableKey,
      );
      if (!mounted) return;
      client = Supabase.instance.client;
      subscription = client!.auth.onAuthStateChange.listen(
        (_) => check(),
        onError: (_) => lock('Please reconnect and try again.'),
      );
      timer = Timer.periodic(const Duration(minutes: 1), (_) => check());
      check();
    } catch (_) {
      if (mounted) {
        lock(
          'Account service unavailable. Check the build configuration and restart.',
        );
      }
    }
  }

  void lock(String message) {
    if (!mounted) return;
    generation++;
    setState(() {
      approved = null;
      status = message;
    });
  }

  Future<void> check() async {
    if (!mounted || client == null) return;
    final user = client!.auth.currentUser;
    if (user == null) {
      lock('');
      return;
    }
    if (widget.personal) {
      if (offline) return;
      setState(() {
        offline = false;
        approved = user.id;
      });
      return;
    }
    if (approved != user.id) lock('Checking access…');
    final request = ++generation;
    try {
      final result = await client!
          .rpc(
            'activate_session',
            params: {'slot_name': kIsWeb ? 'web' : defaultTargetPlatform.name},
          )
          .timeout(const Duration(seconds: 12));
      if (!mounted ||
          request != generation ||
          client!.auth.currentUser?.id != user.id) {
        return;
      }
      if (result == 'active') {
        setState(() => approved = user.id);
      } else {
        lock(switch (result) {
          'occupied' => 'This device slot is in use. Sign out on your previous device or ask for a reset.',
          'pending' =>
            'Waiting for payment approval. Check again after activation.',
          'unverified' => 'Verify your email before continuing.',
          _ => 'Access inactive. Contact the seller.',
        });
      }
    } catch (_) {
      if (request == generation) {
        lock('Could not verify access. Check your connection and retry.');
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    timer?.cancel();
    subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.personal && (offline || !CloudConfig.configured)) {
      return widget.local!();
    }
    if (approved != null) return widget.builder(client!, approved!);
    final auth = client?.auth;
    return MaterialApp(
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380),
                child: Column(
                  children: [
                    const Icon(Icons.auto_stories_rounded, size: 40),
                    const SizedBox(height: 12),
                    const Text(
                      'DailyDashboard',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (widget.personal &&
                        (auth?.currentUser == null) &&
                        status != "Checking access…")
                      TextButton(
                        onPressed: () => setState(() => offline = true),
                        child: const Text('Open local data • no sync'),
                      ),
                    if (auth != null && auth.currentUser == null)
                      _Login(client!)
                    else ...[
                      Text(status, textAlign: TextAlign.center),
                      if (auth != null) ...[
                        FilledButton(
                          onPressed: check,
                          child: const Text('Check again'),
                        ),
                        TextButton(
                          onPressed: () =>
                              auth.signOut(scope: SignOutScope.local),
                          child: const Text('Sign out'),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Login extends StatefulWidget {
  const _Login(this.client);
  final SupabaseClient client;
  @override
  State<_Login> createState() => _LoginState();
}

class _LoginState extends State<_Login> {
  final email = TextEditingController(), password = TextEditingController();
  bool register = false, busy = false, hidden = true;
  String message = '';
  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final address = email.text.trim();
    if (!address.contains('@') ||
        password.text.isEmpty ||
        (register && password.text.length < 10)) {
      setState(
        () => message = 'Enter an email and password. New passwords need at least 10 characters.',
      );
      return;
    }
    setState(() {
      busy = true;
      message = '';
    });
    try {
      final auth = widget.client.auth;
      if (register) {
        await auth.signUp(email: address, password: password.text);
        message = 'Check your email for verification, then sign in. ';
        register = false;
      } else {
        await auth.signInWithPassword(email: address, password: password.text);
      }
    } catch (_) {
      message = 'Could not continue. Check your connection, email verification and password.';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const Text('Sign in to sync your phone and computer.'),
      const SizedBox(height: 16),
      TextField(
        controller: email,
        keyboardType: TextInputType.emailAddress,
        decoration: const InputDecoration(labelText: 'Email'),
      ),
      const SizedBox(height: 12),
      TextField(
        controller: password,
        obscureText: hidden,
        onSubmitted: (_) {
          if (!busy) submit();
        },
        decoration: InputDecoration(
          labelText: 'Password',
          suffixIcon: IconButton(
            tooltip: hidden ? 'Show password' : 'Hide password',
            onPressed: () => setState(() => hidden = !hidden),
            icon: Icon(hidden ? Icons.visibility : Icons.visibility_off),
          ),
        ),
      ),
      const SizedBox(height: 12),
      if (message.isNotEmpty) Text(message),
      FilledButton(
        onPressed: busy ? null : submit,
        child: Text(
          busy
              ? 'Please wait…'
              : register
              ? 'Create account'
              : 'Sign in',
        ),
      ),
      TextButton(
        onPressed: busy
            ? null
            : () => setState(() {
                register = !register;
                message = '';
              }),
        child: Text(register ? 'Back to sign in' : 'Create account'),
      ),
    ],
  );
}
