import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';
import 'package:universal_io/io.dart';

import '../data/local_store.dart';
import '../models/life_record.dart';
import '../services/notification_service.dart';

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
  List<LifeRecord> _records = <LifeRecord>[];
  AppSettings _settings = const AppSettings();
  bool _loading = true;
  String? _error;

  List<LifeRecord> get records => List<LifeRecord>.unmodifiable(_records);
  AppSettings get settings => _settings;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> initialize() async {
    try {
      await _store.open();
      await _notifications.initialize();
      _settings = await _store.loadSettings();
      _records = await _store.allRecords();
    } catch (error) {
      _error = error.toString();
    } finally {
      _loading = false;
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
    if (scheduleNotification && _settings.notificationsEnabled) {
      await _notifications.schedule(
        id: record.id.hashCode & 0x7fffffff,
        title: record.title,
        body: record.note.isEmpty ? 'Scheduled in DailyDashboard' : record.note,
        when: record.occurredAt,
      );
    }
  }

  Future<void> toggleDone(LifeRecord record) =>
      save(record.copyWith(isDone: !record.isDone));

  Future<void> archive(LifeRecord record) =>
      save(record.copyWith(isArchived: !record.isArchived));

  Future<void> delete(LifeRecord record) async {
    _records.removeWhere((item) => item.id == record.id);
    notifyListeners();
    await _store.saveRecord(record.copyWith(deletedAt: DateTime.now().toUtc()));
    await _notifications.cancel(record.id.hashCode & 0x7fffffff);
  }

  Future<void> updateSettings(AppSettings value) async {
    _settings = value;
    notifyListeners();
    await _store.saveSettings(value);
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
}
