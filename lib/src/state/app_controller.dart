import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';
import 'package:universal_io/io.dart';

import '../data/local_store.dart';
import '../models/life_record.dart';
import '../models/nutrition.dart';
import '../services/notification_service.dart';
import '../services/sync_service.dart';

final localStoreProvider = Provider<LocalStore>((ref) => LocalStore());
final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService(),
);
final appControllerProvider = ChangeNotifierProvider<AppController>((ref) {
  final controller = AppController(
    ref.read(localStoreProvider),
    ref.read(notificationServiceProvider),
  );
  controller.initialize();
  return controller;
});

class AppController extends ChangeNotifier {
  AppController(this._store, this._notifications);

  final LocalStore _store;
  final NotificationService _notifications;
  final Uuid _uuid = const Uuid();
  SyncService _syncService = DisabledSyncService();
  Timer? _syncTimer;
  List<LifeRecord> _records = <LifeRecord>[];
  AppSettings _settings = const AppSettings();
  bool _closed = false;
  @override
  void notifyListeners() {
    if (!_closed) super.notifyListeners();
  }

  bool _loading = true;
  bool _initialized = false;
  bool _syncing = false;
  bool _syncRequested = false;
  String? _error;
  String? _syncError;
  DateTime? _lastSyncAt;

  List<LifeRecord> get records => List<LifeRecord>.unmodifiable(_records);
  AppSettings get settings => _settings;
  bool get loading => _loading;
  bool get syncing => _syncing;
  bool get cloudSignedIn => _syncService.enabled;
  String? get error => _error;
  String? get syncError => _syncError;
  DateTime? get lastSyncAt => _lastSyncAt;

  Future<void> initialize() async {
    try {
      await _store.open();
      await _notifications.initialize();
      _settings = await _store.loadSettings();
      _records = await _store.allRecords();
      _initialized = true;
    } catch (error) {
      _error = error.toString();
    } finally {
      _loading = false;
      notifyListeners();
      if (_syncService.enabled) unawaited(syncNow());
    }
  }

  void configureSync(SyncService service) {
    _syncService = service;
    _syncTimer?.cancel();
    _syncTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => unawaited(syncNow()),
    );
    notifyListeners();
    if (_initialized && service.enabled) unawaited(syncNow());
  }

  void cloudSessionChanged() {
    notifyListeners();
    if (_syncService.enabled) unawaited(syncNow());
  }

  Future<void> syncNow() async {
    if (!_initialized || !_syncService.enabled) return;
    if (_syncing) {
      _syncRequested = true;
      return;
    }
    _syncing = true;
    _syncError = null;
    notifyListeners();
    try {
      do {
        _syncRequested = false;
        final remote = await _syncService.pull();
        await _store.mergeRemoteRecords(remote);
        final pending = await _store.pendingRecords();
        for (final record in pending) {
          try {
            await _syncService.push(record);
            await _store.markSynced(record.id);
          } catch (error) {
            await _store.recordSyncFailure(record.id, error);
            _syncError = error.toString();
          }
        }
        try {
          await _syncSettings();
        } catch (error) {
          _syncError = error.toString();
        }
        _records = await _store.allRecords();
        if (_syncError == null) _lastSyncAt = DateTime.now();
      } while (_syncRequested && _syncService.enabled);
    } catch (error) {
      _syncError = error.toString();
    } finally {
      _syncing = false;
      notifyListeners();
    }
  }

  List<LifeRecord> byType(String type, {bool includeArchived = false}) =>
      _records
          .where(
            (item) =>
                item.type == type && (includeArchived || !item.isArchived),
          )
          .toList()
        ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));

  List<LifeRecord> search(String query, {String? type}) {
    final q = query.trim().toLowerCase();
    return _records.where((item) {
      if (type != null && item.type != type) return false;
      if (q.isEmpty) return true;
      return item.title.toLowerCase().contains(q) ||
          item.note.toLowerCase().contains(q) ||
          item.details.values.any(
            (value) => value.toString().toLowerCase().contains(q),
          );
    }).toList();
  }

  LifeRecord draft({
    required String type,
    required String title,
    DateTime? occurredAt,
    double? value,
    String? unit,
    String note = '',
    Map<String, dynamic> details = const <String, dynamic>{},
  }) {
    final now = DateTime.now();
    return LifeRecord(
      id: _uuid.v4(),
      type: type,
      title: title,
      occurredAt: occurredAt ?? now,
      createdAt: now.toUtc(),
      updatedAt: now.toUtc(),
      value: value,
      unit: unit,
      note: note,
      details: details,
    );
  }

  Future<void> save(
    LifeRecord record, {
    bool scheduleNotification = false,
  }) async {
    final index = _records.indexWhere((item) => item.id == record.id);
    if (index < 0) {
      _records.add(record);
    } else {
      _records[index] = record;
    }
    notifyListeners();
    await _store.saveRecord(record);
    if (_syncService.enabled) unawaited(syncNow());
    if (record.type == RecordType.task || record.type == RecordType.alarm) {
      await _notifications.cancel(record.id.hashCode & 0x7fffffff);
    }
    if (scheduleNotification &&
        !record.isArchived &&
        !record.isDone &&
        _settings.notificationsEnabled) {
      await _notifications.schedule(
        id: record.id.hashCode & 0x7fffffff,
        title: record.title,
        body: record.note.isEmpty ? 'Scheduled in DailyDashboard' : record.note,
        when: record.occurredAt,
      );
    }
  }

  Future<void> toggleDone(LifeRecord record) => save(
    record.copyWith(isDone: !record.isDone),
    scheduleNotification: record.type == RecordType.task,
  );

  Future<void> archive(LifeRecord record) => save(
    record.copyWith(isArchived: !record.isArchived),
    scheduleNotification: [
      RecordType.task,
      RecordType.alarm,
    ].contains(record.type),
  );

  Future<void> delete(LifeRecord record) async {
    _records.removeWhere((item) => item.id == record.id);
    notifyListeners();
    await _store.saveRecord(record.copyWith(deletedAt: DateTime.now().toUtc()));
    if (_syncService.enabled) unawaited(syncNow());
    await _notifications.cancel(record.id.hashCode & 0x7fffffff);
  }

  Future<void> updateSettings(AppSettings value) async {
    _settings = value;
    notifyListeners();
    await _store.saveSettings(value, updatedAt: DateTime.now().toUtc());
    if (_syncService.enabled) unawaited(syncNow());
  }

  NutritionMacros nutritionForDay(DateTime day) => _records
      .where(
        (record) =>
            record.type == RecordType.food && _sameDay(record.occurredAt, day),
      )
      .fold(
        const NutritionMacros(),
        (total, record) => total + NutritionMacros.fromRecord(record),
      );

  Future<void> logSavedFood(
    LifeRecord savedFood, {
    required double servings,
    required String mealType,
  }) async {
    final totals = NutritionMacros.fromRecord(savedFood).scaled(servings);
    await save(
      draft(
        type: RecordType.food,
        title: savedFood.title,
        value: totals.calories,
        unit: 'kcal',
        details: <String, dynamic>{
          ...totals.toDetails(),
          'choice': mealType,
          'meal_type': mealType,
          'servings': servings,
          'serving_label':
              savedFood.details['serving_label']?.toString() ?? '1 serving',
          'source_saved_food_id': savedFood.id,
        },
      ),
    );
  }

  Future<void> logSavedMeal(
    LifeRecord template, {
    required double servings,
    required String mealType,
  }) async {
    final totals = NutritionMacros.fromRecord(template).scaled(servings);
    await save(
      draft(
        type: RecordType.food,
        title: template.title,
        value: totals.calories,
        unit: 'kcal',
        details: <String, dynamic>{
          ...totals.toDetails(),
          'choice': mealType,
          'meal_type': mealType,
          'servings': servings,
          'source_meal_template_id': template.id,
          'template_items': template.details['items'] ?? const <dynamic>[],
        },
      ),
    );
  }

  Future<void> _syncSettings() async {
    var local = await _store.loadSettingsSnapshot();
    final remote = await _syncService.pullSettings();

    if (!local.exists) {
      if (remote != null) {
        final received = remote.settings.copyWith(
          localOnly: _settings.localOnly,
        );
        await _store.saveSettings(
          received,
          updatedAt: remote.updatedAt,
          pending: false,
        );
        _settings = received;
        return;
      }
      final now = DateTime.now().toUtc();
      local = SettingsSnapshot(
        settings: _settings,
        updatedAt: now,
        pending: true,
        exists: true,
      );
      await _store.saveSettings(_settings, updatedAt: now);
    }

    if (remote != null && remote.updatedAt.isAfter(local.updatedAt)) {
      final received = remote.settings.copyWith(
        localOnly: local.settings.localOnly,
      );
      await _store.saveSettings(
        received,
        updatedAt: remote.updatedAt,
        pending: false,
      );
      _settings = received;
      return;
    }

    final shouldPush =
        remote == null ||
        local.updatedAt.isAfter(remote.updatedAt) ||
        local.pending;
    if (!shouldPush) return;

    final pushed = await _syncService.pushSettings(local);
    final confirmed = pushed.settings.copyWith(
      localOnly: local.settings.localOnly,
    );
    await _store.saveSettings(
      confirmed,
      updatedAt: pushed.updatedAt,
      pending: false,
    );
    _settings = confirmed;
  }

  Future<bool> requestNotificationPermission() =>
      _notifications.requestPermission();

  double totalForDay(String type, DateTime day) => _records
      .where((item) => item.type == type && _sameDay(item.occurredAt, day))
      .fold(0, (total, item) => total + (item.value ?? 0));

  double detailTotalForDay(String type, String key, DateTime day) => _records
      .where((item) => item.type == type && _sameDay(item.occurredAt, day))
      .fold(0, (total, item) {
        final raw = item.details[key];
        final value = raw is num
            ? raw.toDouble()
            : double.tryParse(raw?.toString() ?? '') ?? 0;
        return total + value;
      });

  List<LifeRecord> recordsForDay(DateTime day) =>
      _records.where((item) => _sameDay(item.occurredAt, day)).toList();

  Future<String> exportAll() async {
    if (kIsWeb) return 'Browser export is not available in this build.';
    final directory = await _store.exportDirectory();
    final stamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final jsonFile = File(p.join(directory, 'daily_dashboard_$stamp.json'));
    await jsonFile.writeAsString(
      const JsonEncoder.withIndent('  ').convert(<String, dynamic>{
        'format': 'daily-dashboard-export-v1',
        'exported_at': DateTime.now().toUtc().toIso8601String(),
        'settings': _settings.toJson(),
        'records': _records.map((item) => item.toJson()).toList(),
      }),
    );
    for (final type in <String>[
      RecordType.transaction,
      RecordType.weight,
      RecordType.food,
      RecordType.workout,
      RecordType.sleep,
      RecordType.habit,
      RecordType.customEntry,
    ]) {
      final buffer = StringBuffer(
        'id,title,occurred_at,value,unit,note,details\n',
      );
      for (final record in byType(type)) {
        buffer.writeln(
          <String>[
            record.id,
            record.title,
            record.occurredAt.toIso8601String(),
            record.value?.toString() ?? '',
            record.unit ?? '',
            record.note,
            jsonEncode(record.details),
          ].map(_csv).join(','),
        );
      }
      await File(p.join(directory, '${type}_$stamp.csv'))
          .writeAsString(buffer.toString());
    }
    return jsonFile.path;
  }

  static String _csv(String value) => '"${value.replaceAll('"', '""')}"';
  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  void dispose() {
    _syncTimer?.cancel();
    _closed = true;
    _syncService = DisabledSyncService();
    super.dispose();
  }
}
