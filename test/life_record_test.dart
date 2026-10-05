import 'package:daily_dashboard/src/models/life_record.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LifeRecord', () {
    test('round-trips through the local database shape', () {
      final now = DateTime.utc(2026, 10, 2, 9, 30);
      final original = LifeRecord(
        id: 'record-1',
        type: RecordType.water,
        title: 'Water',
        occurredAt: now,
        createdAt: now,
        updatedAt: now,
        value: 250,
        unit: 'ml',
        details: const <String, dynamic>{'source': 'quick-add'},
      );

      final restored = LifeRecord.fromDatabase(original.toDatabase());
      expect(restored.id, original.id);
      expect(restored.type, RecordType.water);
      expect(restored.value, 250);
      expect(restored.details['source'], 'quick-add');
    });

    test('copyWith preserves identity and updates completion', () {
      final now = DateTime.utc(2026, 10, 2);
      final task = LifeRecord(
        id: 'task-1',
        type: RecordType.task,
        title: 'Submit report',
        occurredAt: now,
        createdAt: now,
        updatedAt: now,
      );
      final completed = task.copyWith(isDone: true);
      expect(completed.id, task.id);
      expect(completed.isDone, isTrue);
      expect(completed.title, task.title);
    });

    test('round-trips through the Supabase sync envelope', () {
      final original = LifeRecord(
        id: 'fbe2df44-7d34-44d8-8618-04bda4d75170',
        type: RecordType.water,
        title: 'Water',
        occurredAt: DateTime.parse('2026-10-04T06:30:00+05:30'),
        createdAt: DateTime.parse('2026-10-04T01:00:00Z'),
        updatedAt: DateTime.parse('2026-10-04T01:05:00Z'),
        value: 500,
        unit: 'ml',
        details: const <String, dynamic>{'source': 'quick_add'},
      );

      final restored = LifeRecord.fromCloudJson(original.toCloudJson());

      expect(restored.id, original.id);
      expect(restored.value, 500);
      expect(restored.details['source'], 'quick_add');
      expect(restored.updatedAt, original.updatedAt);
      expect(restored.syncState, 'synced');
      expect(original.toCloudJson().containsKey('sync_state'), isFalse);
    });
  });

  test('settings JSON keeps user targets and privacy mode', () {
    const settings = AppSettings(
      currency: 'USD',
      waterTargetMl: 3000,
      localOnly: false,
    );
    final restored = AppSettings.fromJson(settings.toJson());
    expect(restored.currency, 'USD');
    expect(restored.waterTargetMl, 3000);
    expect(restored.localOnly, isFalse);
  });

  test('settings round-trip through the Supabase column shape', () {
    const settings = AppSettings(
      themeMode: 'dark',
      currency: 'USD',
      metricUnits: false,
      weekStartsMonday: false,
      waterTargetMl: 3200,
      calorieTarget: 2450,
      proteinTarget: 150,
      carbsTarget: 280,
      fatTarget: 80,
      notificationsEnabled: false,
      localOnly: false,
    );

    final cloud = settings.toCloudJson();
    final restored = AppSettings.fromCloudJson(cloud);

    expect(restored.themeMode, 'dark');
    expect(restored.currency, 'USD');
    expect(restored.metricUnits, isFalse);
    expect(restored.weekStartsMonday, isFalse);
    expect(restored.waterTargetMl, 3200);
    expect(restored.calorieTarget, 2450);
    expect(restored.proteinTarget, 150);
    expect(restored.carbsTarget, 280);
    expect(restored.fatTarget, 80);
    expect(restored.notificationsEnabled, isFalse);
    expect(cloud.containsKey('localOnly'), isFalse);
  });
}
