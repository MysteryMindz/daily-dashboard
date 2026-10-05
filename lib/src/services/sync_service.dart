import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/life_record.dart';

class CloudConfig {
  static const url = String.fromEnvironment('SUPABASE_URL');
  static const _publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );
  static const _legacyAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static String get publishableKey =>
      _publishableKey.isNotEmpty ? _publishableKey : _legacyAnonKey;
  static bool get configured => url.isNotEmpty && publishableKey.isNotEmpty;
}

abstract class SyncService {
  bool get enabled;
  Future<List<LifeRecord>> pull();
  Future<void> push(LifeRecord record);
  Future<SettingsSnapshot?> pullSettings();
  Future<SettingsSnapshot> pushSettings(SettingsSnapshot snapshot);
}

class DisabledSyncService implements SyncService {
  @override
  bool get enabled => false;
  @override
  Future<List<LifeRecord>> pull() async => const <LifeRecord>[];
  @override
  Future<void> push(LifeRecord record) async {}
  @override
  Future<SettingsSnapshot?> pullSettings() async => null;
  @override
  Future<SettingsSnapshot> pushSettings(SettingsSnapshot snapshot) async =>
      snapshot;
}

class SupabaseSyncService implements SyncService {
  SupabaseSyncService(this.client);
  final SupabaseClient client;

  @override
  bool get enabled => client.auth.currentUser != null;

  @override
  Future<List<LifeRecord>> pull() async {
    if (!enabled) return const <LifeRecord>[];
    final rows = await client
        .from('app_records')
        .select()
        .eq('user_id', client.auth.currentUser!.id)
        .order('updated_at');
    return rows
        .map((row) => LifeRecord.fromCloudJson(Map<String, dynamic>.from(row)))
        .toList();
  }

  @override
  Future<void> push(LifeRecord record) async {
    if (!enabled) return;
    await client.from('app_records').upsert(<String, dynamic>{
      ...record.toCloudJson(),
      'user_id': client.auth.currentUser!.id,
    });
  }

  @override
  Future<SettingsSnapshot?> pullSettings() async {
    if (!enabled) return null;
    final row = await client
        .from('user_settings')
        .select()
        .eq('user_id', client.auth.currentUser!.id)
        .maybeSingle();
    if (row == null) return null;
    return SettingsSnapshot(
      settings: AppSettings.fromCloudJson(row),
      updatedAt: DateTime.parse(row['updated_at']! as String).toUtc(),
      pending: false,
      exists: true,
    );
  }

  @override
  Future<SettingsSnapshot> pushSettings(SettingsSnapshot snapshot) async {
    if (!enabled) return snapshot;
    final row = await client
        .from('user_settings')
        .upsert(<String, dynamic>{
          ...snapshot.settings.toCloudJson(),
          'user_id': client.auth.currentUser!.id,
        }, onConflict: 'user_id')
        .select()
        .single();
    return SettingsSnapshot(
      settings: AppSettings.fromCloudJson(row),
      updatedAt: DateTime.parse(row['updated_at']! as String).toUtc(),
      pending: false,
      exists: true,
    );
  }
}
