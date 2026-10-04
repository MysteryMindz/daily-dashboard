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
}

class DisabledSyncService implements SyncService {
  @override
  bool get enabled => false;
  @override
  Future<List<LifeRecord>> pull() async => const <LifeRecord>[];
  @override
  Future<void> push(LifeRecord record) async {}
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
}
