import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/life_record.dart';

class CloudConfig {
  static const url = String.fromEnvironment('SUPABASE_URL');
  static const anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static bool get configured => url.isNotEmpty && anonKey.isNotEmpty;
}

abstract class SyncService {
  bool get enabled;
  Future<void> push(LifeRecord record);
}

class DisabledSyncService implements SyncService {
  @override
  bool get enabled => false;
  @override
  Future<void> push(LifeRecord record) async {}
}

class SupabaseSyncService implements SyncService {
  SupabaseSyncService(this.client);
  final SupabaseClient client;

  @override
  bool get enabled => client.auth.currentUser != null;

  @override
  Future<void> push(LifeRecord record) async {
    if (!enabled) return;
    await client.from('app_records').upsert(<String, dynamic>{
      ...record.toJson(),
      'user_id': client.auth.currentUser!.id,
    });
  }
}
