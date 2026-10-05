import 'dart:convert';

class RecordType {
  static const task = 'task';
  static const alarm = 'alarm';
  static const note = 'note';
  static const weight = 'weight';
  static const body = 'body';
  static const workout = 'workout';
  static const food = 'food';
  static const water = 'water';
  static const sleep = 'sleep';
  static const habit = 'habit';
  static const routine = 'routine';
  static const customTracker = 'custom_tracker';
  static const customEntry = 'custom_entry';
  static const transaction = 'transaction';
  static const budget = 'budget';
  static const subscription = 'subscription';
  static const journal = 'journal';
  static const exercise = 'exercise';
  static const workoutTemplate = 'workout_template';
  static const foodLibrary = 'food_library';
  static const savedMeal = 'saved_meal';

  static const all = <String>[
    task,
    alarm,
    note,
    weight,
    body,
    workout,
    food,
    water,
    sleep,
    habit,
    routine,
    customTracker,
    customEntry,
    transaction,
    budget,
    subscription,
    journal,
    exercise,
    workoutTemplate,
    foodLibrary,
    savedMeal,
  ];
}

class LifeRecord {
  const LifeRecord({
    required this.id,
    required this.type,
    required this.title,
    required this.occurredAt,
    required this.createdAt,
    required this.updatedAt,
    this.value,
    this.unit,
    this.note = '',
    this.isDone = false,
    this.isArchived = false,
    this.color,
    this.details = const <String, dynamic>{},
    this.deletedAt,
    this.syncState = 'pending',
  });

  final String id;
  final String type;
  final String title;
  final DateTime occurredAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final double? value;
  final String? unit;
  final String note;
  final bool isDone;
  final bool isArchived;
  final int? color;
  final Map<String, dynamic> details;
  final DateTime? deletedAt;
  final String syncState;

  LifeRecord copyWith({
    String? title,
    DateTime? occurredAt,
    DateTime? updatedAt,
    double? value,
    String? unit,
    String? note,
    bool? isDone,
    bool? isArchived,
    int? color,
    Map<String, dynamic>? details,
    DateTime? deletedAt,
    String? syncState,
  }) => LifeRecord(
    id: id,
    type: type,
    title: title ?? this.title,
    occurredAt: occurredAt ?? this.occurredAt,
    createdAt: createdAt,
    updatedAt: updatedAt ?? DateTime.now().toUtc(),
    value: value ?? this.value,
    unit: unit ?? this.unit,
    note: note ?? this.note,
    isDone: isDone ?? this.isDone,
    isArchived: isArchived ?? this.isArchived,
    color: color ?? this.color,
    details: details ?? this.details,
    deletedAt: deletedAt ?? this.deletedAt,
    syncState: syncState ?? this.syncState,
  );

  Map<String, Object?> toDatabase() => <String, Object?>{
    'id': id,
    'type': type,
    'title': title,
    'occurred_at': occurredAt.toUtc().toIso8601String(),
    'created_at': createdAt.toUtc().toIso8601String(),
    'updated_at': updatedAt.toUtc().toIso8601String(),
    'value': value,
    'unit': unit,
    'note': note,
    'is_done': isDone ? 1 : 0,
    'is_archived': isArchived ? 1 : 0,
    'color': color,
    'details': jsonEncode(details),
    'deleted_at': deletedAt?.toUtc().toIso8601String(),
    'sync_state': syncState,
  };

  Map<String, dynamic> toJson() => <String, dynamic>{
    ...toDatabase(),
    'is_done': isDone,
    'is_archived': isArchived,
    'details': details,
  };

  Map<String, dynamic> toCloudJson() => <String, dynamic>{
    'id': id,
    'type': type,
    'title': title,
    'occurred_at': occurredAt.toUtc().toIso8601String(),
    'created_at': createdAt.toUtc().toIso8601String(),
    'updated_at': updatedAt.toUtc().toIso8601String(),
    'value': value,
    'unit': unit,
    'note': note,
    'is_done': isDone,
    'is_archived': isArchived,
    'color': color,
    'details': details,
    'deleted_at': deletedAt?.toUtc().toIso8601String(),
  };

  factory LifeRecord.fromCloudJson(Map<String, dynamic> json) => LifeRecord(
    id: json['id']! as String,
    type: json['type']! as String,
    title: json['title']! as String,
    occurredAt: DateTime.parse(json['occurred_at']! as String).toLocal(),
    createdAt: DateTime.parse(json['created_at']! as String),
    updatedAt: DateTime.parse(json['updated_at']! as String),
    value: (json['value'] as num?)?.toDouble(),
    unit: json['unit'] as String?,
    note: json['note'] as String? ?? '',
    isDone: json['is_done'] as bool? ?? false,
    isArchived: json['is_archived'] as bool? ?? false,
    color: json['color'] as int?,
    details: Map<String, dynamic>.from(
      json['details'] as Map? ?? const <String, dynamic>{},
    ),
    deletedAt: json['deleted_at'] == null
        ? null
        : DateTime.parse(json['deleted_at']! as String),
    syncState: 'synced',
  );

  factory LifeRecord.fromDatabase(Map<String, Object?> map) => LifeRecord(
    id: map['id']! as String,
    type: map['type']! as String,
    title: map['title']! as String,
    occurredAt: DateTime.parse(map['occurred_at']! as String).toLocal(),
    createdAt: DateTime.parse(map['created_at']! as String),
    updatedAt: DateTime.parse(map['updated_at']! as String),
    value: (map['value'] as num?)?.toDouble(),
    unit: map['unit'] as String?,
    note: map['note'] as String? ?? '',
    isDone: (map['is_done'] as int? ?? 0) == 1,
    isArchived: (map['is_archived'] as int? ?? 0) == 1,
    color: map['color'] as int?,
    details:
        jsonDecode(map['details'] as String? ?? '{}') as Map<String, dynamic>,
    deletedAt: map['deleted_at'] == null
        ? null
        : DateTime.parse(map['deleted_at']! as String),
    syncState: map['sync_state'] as String? ?? 'pending',
  );
}

class AppSettings {
  const AppSettings({
    this.themeMode = 'system',
    this.currency = 'INR',
    this.metricUnits = true,
    this.weekStartsMonday = true,
    this.waterTargetMl = 2500,
    this.calorieTarget = 2200,
    this.proteinTarget = 120,
    this.carbsTarget = 250,
    this.fatTarget = 70,
    this.notificationsEnabled = true,
    this.localOnly = true,
  });

  final String themeMode;
  final String currency;
  final bool metricUnits;
  final bool weekStartsMonday;
  final int waterTargetMl;
  final int calorieTarget;
  final int proteinTarget;
  final int carbsTarget;
  final int fatTarget;
  final bool notificationsEnabled;
  final bool localOnly;

  AppSettings copyWith({
    String? themeMode,
    String? currency,
    bool? metricUnits,
    bool? weekStartsMonday,
    int? waterTargetMl,
    int? calorieTarget,
    int? proteinTarget,
    int? carbsTarget,
    int? fatTarget,
    bool? notificationsEnabled,
    bool? localOnly,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    currency: currency ?? this.currency,
    metricUnits: metricUnits ?? this.metricUnits,
    weekStartsMonday: weekStartsMonday ?? this.weekStartsMonday,
    waterTargetMl: waterTargetMl ?? this.waterTargetMl,
    calorieTarget: calorieTarget ?? this.calorieTarget,
    proteinTarget: proteinTarget ?? this.proteinTarget,
    carbsTarget: carbsTarget ?? this.carbsTarget,
    fatTarget: fatTarget ?? this.fatTarget,
    notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    localOnly: localOnly ?? this.localOnly,
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'themeMode': themeMode,
    'currency': currency,
    'metricUnits': metricUnits,
    'weekStartsMonday': weekStartsMonday,
    'waterTargetMl': waterTargetMl,
    'calorieTarget': calorieTarget,
    'proteinTarget': proteinTarget,
    'carbsTarget': carbsTarget,
    'fatTarget': fatTarget,
    'notificationsEnabled': notificationsEnabled,
    'localOnly': localOnly,
  };

  Map<String, dynamic> toCloudJson() => <String, dynamic>{
    'theme': themeMode,
    'currency': currency,
    'metric_units': metricUnits,
    'week_starts_monday': weekStartsMonday,
    'notifications_enabled': notificationsEnabled,
    'water_target_ml': waterTargetMl,
    'calorie_target': calorieTarget,
    'protein_target': proteinTarget,
    'carbs_target': carbsTarget,
    'fat_target': fatTarget,
  };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
    themeMode: json['themeMode'] as String? ?? 'system',
    currency: json['currency'] as String? ?? 'INR',
    metricUnits: json['metricUnits'] as bool? ?? true,
    weekStartsMonday: json['weekStartsMonday'] as bool? ?? true,
    waterTargetMl: json['waterTargetMl'] as int? ?? 2500,
    calorieTarget: json['calorieTarget'] as int? ?? 2200,
    proteinTarget: json['proteinTarget'] as int? ?? 120,
    carbsTarget: json['carbsTarget'] as int? ?? 250,
    fatTarget: json['fatTarget'] as int? ?? 70,
    notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
    localOnly: json['localOnly'] as bool? ?? true,
  );

  factory AppSettings.fromCloudJson(Map<String, dynamic> json) => AppSettings(
    themeMode: json['theme'] as String? ?? 'system',
    currency: json['currency'] as String? ?? 'INR',
    metricUnits: json['metric_units'] as bool? ?? true,
    weekStartsMonday: json['week_starts_monday'] as bool? ?? true,
    waterTargetMl: _cloudInt(json['water_target_ml'], 2500),
    calorieTarget: _cloudInt(json['calorie_target'], 2200),
    proteinTarget: _cloudInt(json['protein_target'], 120),
    carbsTarget: _cloudInt(json['carbs_target'], 250),
    fatTarget: _cloudInt(json['fat_target'], 70),
    notificationsEnabled: json['notifications_enabled'] as bool? ?? true,
  );

  static int _cloudInt(Object? value, int fallback) => switch (value) {
    num number => number.toInt(),
    String text => int.tryParse(text) ?? fallback,
    _ => fallback,
  };
}

class SettingsSnapshot {
  const SettingsSnapshot({
    required this.settings,
    required this.updatedAt,
    required this.pending,
    required this.exists,
  });

  final AppSettings settings;
  final DateTime updatedAt;
  final bool pending;
  final bool exists;
}
