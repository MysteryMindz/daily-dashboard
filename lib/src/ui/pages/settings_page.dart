import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../state/app_controller.dart';
import '../common.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key, required this.cloudReady});
  final bool cloudReady;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ref.watch(appControllerProvider);
    final s = c.settings;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: <Widget>[
        const PageHeader(
          title: 'Settings',
          subtitle: 'Defaults, privacy, sync and backups',
        ),
        const SizedBox(height: 18),
        _SettingsSection(
          title: 'Appearance',
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.palette_outlined),
              title: const Text('Theme'),
              trailing: DropdownButton<String>(
                value: s.themeMode,
                underline: const SizedBox.shrink(),
                items: const <DropdownMenuItem<String>>[
                  DropdownMenuItem(value: 'system', child: Text('System')),
                  DropdownMenuItem(value: 'light', child: Text('Light')),
                  DropdownMenuItem(value: 'dark', child: Text('Dark')),
                ],
                onChanged: (value) =>
                    c.updateSettings(s.copyWith(themeMode: value)),
              ),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.straighten),
              title: const Text('Metric units'),
              subtitle: Text(
                s.metricUnits
                    ? 'Kilograms, centimetres and millilitres'
                    : 'Pounds, inches and fluid ounces',
              ),
              value: s.metricUnits,
              onChanged: (value) =>
                  c.updateSettings(s.copyWith(metricUnits: value)),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.calendar_view_week_outlined),
              title: const Text('Week starts on Monday'),
              value: s.weekStartsMonday,
              onChanged: (value) =>
                  c.updateSettings(s.copyWith(weekStartsMonday: value)),
            ),
            ListTile(
              leading: const Icon(Icons.currency_rupee),
              title: const Text('Currency'),
              subtitle: const Text('Default is INR'),
              trailing: SizedBox(
                width: 110,
                child: TextFormField(
                  initialValue: s.currency,
                  textAlign: TextAlign.end,
                  decoration: const InputDecoration(isDense: true),
                  onFieldSubmitted: (value) => c.updateSettings(
                    s.copyWith(currency: value.trim().toUpperCase()),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _SettingsSection(
          title: 'Daily targets',
          children: <Widget>[
            _TargetTile(
              icon: Icons.water_drop_outlined,
              label: 'Water',
              value: s.waterTargetMl,
              unit: 'ml',
              onSave: (v) => c.updateSettings(s.copyWith(waterTargetMl: v)),
            ),
            _TargetTile(
              icon: Icons.local_fire_department_outlined,
              label: 'Calories',
              value: s.calorieTarget,
              unit: 'kcal',
              onSave: (v) => c.updateSettings(s.copyWith(calorieTarget: v)),
            ),
            _TargetTile(
              icon: Icons.fitness_center_outlined,
              label: 'Protein',
              value: s.proteinTarget,
              unit: 'g',
              onSave: (v) => c.updateSettings(s.copyWith(proteinTarget: v)),
            ),
            _TargetTile(
              icon: Icons.grain_outlined,
              label: 'Carbs',
              value: s.carbsTarget,
              unit: 'g',
              onSave: (v) => c.updateSettings(s.copyWith(carbsTarget: v)),
            ),
            _TargetTile(
              icon: Icons.opacity_outlined,
              label: 'Fat',
              value: s.fatTarget,
              unit: 'g',
              onSave: (v) => c.updateSettings(s.copyWith(fatTarget: v)),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _SettingsSection(
          title: 'Notifications',
          children: <Widget>[
            SwitchListTile(
              secondary: const Icon(Icons.notifications_active_outlined),
              title: const Text('Reminders and alarms'),
              subtitle: const Text(
                'Scheduled locally on supported operating systems',
              ),
              value: s.notificationsEnabled,
              onChanged: (value) async {
                if (value) await c.requestNotificationPermission();
                await c.updateSettings(s.copyWith(notificationsEnabled: value));
              },
            ),
            const ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('Exact alarm limitations'),
              subtitle: Text(
                'Android may require exact-alarm permission and battery exemptions. Windows does not support scheduled alerts in this V1. DailyDashboard never attempts to bypass OS power or security policies.',
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _SettingsSection(
          title: 'Cloud sync',
          children: <Widget>[
            ListTile(
              leading: Icon(
                cloudReady
                    ? Icons.cloud_done_outlined
                    : Icons.cloud_off_outlined,
              ),
              title: Text(
                cloudReady ? 'Supabase configured' : 'Local-only mode',
              ),
              subtitle: Text(
                cloudReady
                    ? c.cloudSignedIn
                          ? 'Signed in as ${Supabase.instance.client.auth.currentUser?.email ?? 'your account'}. Local changes remain available offline.'
                          : 'Sign in to sync this device. Local changes remain available offline.'
                    : 'All features work locally. Add SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY at build time to enable accounts and sync.',
              ),
              trailing: cloudReady
                  ? OutlinedButton(
                      onPressed: () => _showAuth(context),
                      child: const Text('Account'),
                    )
                  : null,
            ),
            if (cloudReady && c.cloudSignedIn)
              ListTile(
                leading: const Icon(Icons.sync),
                title: Text(c.syncing ? 'Syncing…' : 'Sync now'),
                subtitle: Text(
                  c.syncError != null
                      ? 'Last attempt needs attention: ${c.syncError}'
                      : c.lastSyncAt == null
                      ? 'Waiting for the first sync'
                      : 'Last synced ${DateFormat('d MMM, h:mm a').format(c.lastSyncAt!.toLocal())}',
                ),
                trailing: c.syncing
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.chevron_right),
                onTap: c.syncing ? null : c.syncNow,
              ),
            if (cloudReady && c.cloudSignedIn)
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Sign out'),
                subtitle: Text(
                  Supabase.instance.client.auth.currentUser?.email ?? '',
                ),
                onTap: () async {
                  await Supabase.instance.client.auth.signOut();
                  c.cloudSessionChanged();
                },
              ),
            const ListTile(
              leading: Icon(Icons.delete_forever_outlined),
              enabled: false,
              title: Text('Delete cloud account'),
              subtitle: Text(
                'The secure server-side deletion function is intentionally left disabled until a Supabase project is connected. Local data can still be deleted entry by entry.',
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _SettingsSection(
          title: 'Backup & privacy',
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.file_download_outlined),
              title: const Text('Export all data'),
              subtitle: const Text(
                'JSON backup plus CSV files for key modules',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final path = await c.exportAll();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Export saved to $path'),
                      duration: const Duration(seconds: 8),
                    ),
                  );
                }
              },
            ),
            const ListTile(
              leading: Icon(Icons.fingerprint),
              enabled: false,
              title: Text('App lock / biometrics'),
              subtitle: Text(
                'Interface reserved for a platform-specific follow-up; no false security is claimed in this build.',
              ),
            ),
            const ListTile(
              leading: Icon(Icons.privacy_tip_outlined),
              title: Text('Privacy'),
              subtitle: Text(
                'Your local database stays on this device. DailyDashboard contains no analytics, advertising, AI, bank connections, or social features.',
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Center(
          child: Text(
            'DailyDashboard 1.0.0  •  Local-first personal tracker',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Future<void> _showAuth(BuildContext context) async {
    final email = TextEditingController();
    final password = TextEditingController();
    bool signUp = false;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(signUp ? 'Create account' : 'Sign in'),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                TextField(
                  controller: email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: password,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Password'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => setDialogState(() => signUp = !signUp),
                  child: Text(
                    signUp
                        ? 'Already have an account? Sign in'
                        : 'New here? Create an account',
                  ),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                try {
                  if (signUp) {
                    await Supabase.instance.client.auth.signUp(
                      email: email.text.trim(),
                      password: password.text,
                    );
                  } else {
                    await Supabase.instance.client.auth.signInWithPassword(
                      email: email.text.trim(),
                      password: password.text,
                    );
                  }
                  if (dialogContext.mounted) {
                    Navigator.pop(dialogContext);
                  }
                } on AuthException catch (error) {
                  if (dialogContext.mounted) {
                    ScaffoldMessenger.of(dialogContext)
                        .showSnackBar(SnackBar(content: Text(error.message)));
                  }
                }
              },
              child: Text(signUp ? 'Create' : 'Sign in'),
            ),
          ],
        ),
      ),
    );
    email.dispose();
    password.dispose();
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.children});
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => SectionCard(
    title: title,
    child: Column(children: children),
  );
}

class _TargetTile extends StatelessWidget {
  const _TargetTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
    required this.onSave,
  });
  final IconData icon;
  final String label;
  final int value;
  final String unit;
  final ValueChanged<int> onSave;
  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon),
    title: Text(label),
    trailing: Text('$value $unit'),
    onTap: () async {
      final input = TextEditingController(text: '$value');
      final result = await showDialog<int>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text('$label target'),
          content: TextField(
            controller: input,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(suffixText: unit),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, int.tryParse(input.text)),
              child: const Text('Save'),
            ),
          ],
        ),
      );
      input.dispose();
      if (result != null && result > 0) onSave(result);
    },
  );
}
