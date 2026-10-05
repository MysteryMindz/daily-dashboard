import 'life_record.dart';

class NutritionMacros {
  const NutritionMacros({
    this.calories = 0,
    this.protein = 0,
    this.carbs = 0,
    this.fat = 0,
  });

  final double calories;
  final double protein;
  final double carbs;
  final double fat;

  factory NutritionMacros.fromRecord(LifeRecord record) => NutritionMacros(
    calories: record.value ?? 0,
    protein: _number(
      record.details['protein_g'] ?? record.details['secondary'],
    ),
    carbs: _number(record.details['carbs_g'] ?? record.details['third']),
    fat: _number(record.details['fat_g'] ?? record.details['fourth']),
  );

  NutritionMacros scaled(double multiplier) => NutritionMacros(
    calories: calories * multiplier,
    protein: protein * multiplier,
    carbs: carbs * multiplier,
    fat: fat * multiplier,
  );

  NutritionMacros operator +(NutritionMacros other) => NutritionMacros(
    calories: calories + other.calories,
    protein: protein + other.protein,
    carbs: carbs + other.carbs,
    fat: fat + other.fat,
  );

  Map<String, dynamic> toDetails() => <String, dynamic>{
    'protein_g': protein,
    'carbs_g': carbs,
    'fat_g': fat,
    // Retain the V1 keys so existing summary code and exports stay compatible.
    'secondary': protein.toString(),
    'third': carbs.toString(),
    'fourth': fat.toString(),
  };

  static double _number(Object? value) => switch (value) {
    num number => number.toDouble(),
    String text => double.tryParse(text.trim()) ?? 0,
    _ => 0,
  };
}

class MealTemplateItem {
  const MealTemplateItem({
    required this.foodId,
    required this.name,
    required this.servings,
    required this.servingLabel,
    required this.macrosPerServing,
  });

  final String foodId;
  final String name;
  final double servings;
  final String servingLabel;
  final NutritionMacros macrosPerServing;

  NutritionMacros get totals => macrosPerServing.scaled(servings);

  factory MealTemplateItem.fromSavedFood(
    LifeRecord food, {
    required double servings,
  }) => MealTemplateItem(
    foodId: food.id,
    name: food.title,
    servings: servings,
    servingLabel:
        food.details['serving_label']?.toString().trim().isNotEmpty == true
        ? food.details['serving_label'].toString().trim()
        : '1 serving',
    macrosPerServing: NutritionMacros.fromRecord(food),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'food_id': foodId,
    'name': name,
    'servings': servings,
    'serving_label': servingLabel,
    'calories': macrosPerServing.calories,
    'protein_g': macrosPerServing.protein,
    'carbs_g': macrosPerServing.carbs,
    'fat_g': macrosPerServing.fat,
  };

  factory MealTemplateItem.fromJson(Map<String, dynamic> json) =>
      MealTemplateItem(
        foodId: json['food_id']?.toString() ?? '',
        name: json['name']?.toString() ?? 'Food',
        servings: _number(json['servings'], fallback: 1),
        servingLabel: json['serving_label']?.toString() ?? '1 serving',
        macrosPerServing: NutritionMacros(
          calories: _number(json['calories']),
          protein: _number(json['protein_g']),
          carbs: _number(json['carbs_g']),
          fat: _number(json['fat_g']),
        ),
      );

  static double _number(Object? value, {double fallback = 0}) =>
      switch (value) {
        num number => number.toDouble(),
        String text => double.tryParse(text.trim()) ?? fallback,
        _ => fallback,
      };
}

List<MealTemplateItem> mealTemplateItems(LifeRecord template) {
  final raw = template.details['items'];
  if (raw is! List) return const <MealTemplateItem>[];
  return raw
      .whereType<Map>()
      .map((item) => MealTemplateItem.fromJson(Map<String, dynamic>.from(item)))
      .toList();
}

NutritionMacros mealTemplateTotals(Iterable<MealTemplateItem> items) =>
    items.fold(const NutritionMacros(), (total, item) => total + item.totals);
