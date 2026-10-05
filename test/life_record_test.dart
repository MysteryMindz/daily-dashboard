import 'package:daily_dashboard/src/models/life_record.dart';
import 'package:daily_dashboard/src/models/nutrition.dart';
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

  group('Nutrition presets', () {
    test('saved food scales calories and macros by servings', () {
      final food = LifeRecord(
        id: 'food-1',
        type: RecordType.foodLibrary,
        title: 'Greek yogurt',
        occurredAt: DateTime.utc(2026, 10, 5),
        createdAt: DateTime.utc(2026, 10, 5),
        updatedAt: DateTime.utc(2026, 10, 5),
        value: 120,
        unit: 'kcal',
        details: const <String, dynamic>{
          'protein_g': 18,
          'carbs_g': 8,
          'fat_g': 2,
          'serving_label': '170 g tub',
        },
      );

      final totals = NutritionMacros.fromRecord(food).scaled(1.5);

      expect(totals.calories, 180);
      expect(totals.protein, 27);
      expect(totals.carbs, 12);
      expect(totals.fat, 3);
    });

    test('meal template items serialize and calculate totals', () {
      const item = MealTemplateItem(
        foodId: 'food-1',
        name: 'Oats',
        servings: 2,
        servingLabel: '40 g',
        macrosPerServing: NutritionMacros(
          calories: 150,
          protein: 5,
          carbs: 27,
          fat: 3,
        ),
      );

      final restored = MealTemplateItem.fromJson(item.toJson());
      final totals = mealTemplateTotals(<MealTemplateItem>[restored]);

      expect(restored.servingLabel, '40 g');
      expect(totals.calories, 300);
      expect(totals.protein, 10);
      expect(totals.carbs, 54);
      expect(totals.fat, 6);
    });

    test('legacy macro keys remain readable', () {
      final food = LifeRecord(
        id: 'legacy-food',
        type: RecordType.food,
        title: 'Legacy food',
        occurredAt: DateTime.utc(2026, 10, 5),
        createdAt: DateTime.utc(2026, 10, 5),
        updatedAt: DateTime.utc(2026, 10, 5),
        value: 200,
        details: const <String, dynamic>{
          'secondary': '12',
          'third': '20',
          'fourth': '7',
        },
      );

      final macros = NutritionMacros.fromRecord(food);

      expect(macros.protein, 12);
      expect(macros.carbs, 20);
      expect(macros.fat, 7);
    });
  });
}
