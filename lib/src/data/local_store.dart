import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:universal_io/io.dart';

import '../models/life_record.dart';

class LocalStore {
  LocalStore({this.owner});
  final String? owner;
  String get databaseName => owner == null
      ? 'daily_dashboard.sqlite'
      : 'daily_dashboard_$owner.sqlite';
  Database? _database;
  final List<LifeRecord> _webRecords = <LifeRecord>[];
  AppSettings _webSettings = const AppSettings();
  DateTime _webSettingsUpdatedAt = DateTime.fromMillisecondsSinceEpoch(
    0,
    isUtc: true,
  );
  bool _webSettingsPending = false;
  bool _webSettingsExist = false;

  Future<void> open() async {
    if (kIsWeb) return;
    if (Platform.isWindows || Platform.isLinux) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    final base = await getApplicationSupportDirectory();
    await base.create(recursive: true);
    _database = await openDatabase(
      p.join(base.path, databaseName),
      version: 2,
      onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE records (
            id TEXT PRIMARY KEY,
            type TEXT NOT NULL,
            title TEXT NOT NULL,
            occurred_at TEXT NOT NULL,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            value REAL,
            unit TEXT,
            note TEXT NOT NULL DEFAULT '',
            is_done INTEGER NOT NULL DEFAULT 0,
            is_archived INTEGER NOT NULL DEFAULT 0,
            color INTEGER,
            details TEXT NOT NULL DEFAULT '{}',
            deleted_at TEXT,
            sync_state TEXT NOT NULL DEFAULT 'pending'
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_records_type_date ON records(type, occurred_at DESC)',
        );
        await db.execute(
          'CREATE INDEX idx_records_updated ON records(updated_at)',
        );
        await db.execute('''
          CREATE TABLE settings (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            sync_state TEXT NOT NULL DEFAULT 'pending'
          )
        ''');
        await db.execute('''
          CREATE TABLE sync_queue (
            record_id TEXT PRIMARY KEY,
            operation TEXT NOT NULL,
            queued_at TEXT NOT NULL,
            attempts INTEGER NOT NULL DEFAULT 0,
            last_error TEXT
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            "ALTER TABLE settings ADD COLUMN sync_state TEXT NOT NULL DEFAULT 'pending'",
          );
        }
      },
    );
  }

  Future<List<LifeRecord>> allRecords() async {
    if (kIsWeb) {
      return _webRecords.where((item) => item.deletedAt == null).toList();
    }
    final rows = await _database!.query(
      'records',
      where: 'deleted_at IS NULL',
      orderBy: 'occurred_at DESC',
    );
    return rows.map(LifeRecord.fromDatabase).toList();
  }

  Future<void> saveRecord(LifeRecord record) async {
    final pendingRecord = record.copyWith(
      updatedAt: record.updatedAt,
      syncState: 'pending',
    );
    if (kIsWeb) {
      _webRecords.removeWhere((item) => item.id == record.id);
      _webRecords.add(pendingRecord);
      return;
    }
    await _database!.transaction((txn) async {
      await txn.insert(
        'records',
        pendingRecord.toDatabase(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await txn.insert('sync_queue', <String, Object?>{
        'record_id': pendingRecord.id,
        'operation': pendingRecord.deletedAt == null ? 'upsert' : 'delete',
        'queued_at': DateTime.now().toUtc().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    });
  }

  Future<List<LifeRecord>> pendingRecords() async {
    if (kIsWeb) {
      return _webRecords.where((item) => item.syncState == 'pending').toList();
    }
    final rows = await _database!.rawQuery('''
      SELECT records.*
      FROM records
      INNER JOIN sync_queue ON sync_queue.record_id = records.id
      ORDER BY sync_queue.queued_at ASC
    ''');
    return rows.map(LifeRecord.fromDatabase).toList();
  }

  Future<void> markSynced(String recordId) async {
    if (kIsWeb) {
      final index = _webRecords.indexWhere((item) => item.id == recordId);
      if (index >= 0) {
        final current = _webRecords[index];
        _webRecords[index] = current.copyWith(
          updatedAt: current.updatedAt,
          syncState: 'synced',
        );
      }
      return;
    }
    await _database!.transaction((txn) async {
      await txn.update(
        'records',
        <String, Object?>{'sync_state': 'synced'},
        where: 'id = ?',
        whereArgs: <Object?>[recordId],
      );
      await txn.delete(
        'sync_queue',
        where: 'record_id = ?',
        whereArgs: <Object?>[recordId],
      );
    });
  }

  Future<void> recordSyncFailure(String recordId, Object error) async {
    if (kIsWeb) return;
    await _database!.rawUpdate(
      '''
      UPDATE sync_queue
      SET attempts = attempts + 1, last_error = ?
      WHERE record_id = ?
      ''',
      <Object?>[error.toString(), recordId],
    );
  }

  Future<void> mergeRemoteRecords(List<LifeRecord> remoteRecords) async {
    if (kIsWeb) {
      for (final remote in remoteRecords) {
        final index = _webRecords.indexWhere((item) => item.id == remote.id);
        if (index < 0) {
          _webRecords.add(remote);
          continue;
        }
        final local = _webRecords[index];
        if (remote.updatedAt.isAfter(local.updatedAt)) {
          _webRecords[index] = remote;
        }
      }
      return;
    }
    await _database!.transaction((txn) async {
      for (final remote in remoteRecords) {
        final rows = await txn.query(
          'records',
          where: 'id = ?',
          whereArgs: <Object?>[remote.id],
          limit: 1,
        );
        final shouldUseRemote =
            rows.isEmpty ||
            remote.updatedAt.isAfter(
              LifeRecord.fromDatabase(rows.first).updatedAt,
            );
        if (!shouldUseRemote) continue;
        await txn.insert(
          'records',
          remote.toDatabase(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        await txn.delete(
          'sync_queue',
          where: 'record_id = ?',
          whereArgs: <Object?>[remote.id],
        );
      }
    });
  }

  Future<AppSettings> loadSettings() async {
    return (await loadSettingsSnapshot()).settings;
  }

  Future<SettingsSnapshot> loadSettingsSnapshot() async {
    if (kIsWeb) {
      return SettingsSnapshot(
        settings: _webSettings,
        updatedAt: _webSettingsUpdatedAt,
        pending: _webSettingsPending,
        exists: _webSettingsExist,
      );
    }
    final rows = await _database!.query(
      'settings',
      where: 'key = ?',
      whereArgs: <Object?>['app'],
    );
    if (rows.isEmpty) {
      return SettingsSnapshot(
        settings: const AppSettings(),
        updatedAt: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
        pending: false,
        exists: false,
      );
    }
    final row = rows.first;
    return SettingsSnapshot(
      settings: AppSettings.fromJson(
        jsonDecode(row['value']! as String) as Map<String, dynamic>,
      ),
      updatedAt: DateTime.parse(row['updated_at']! as String).toUtc(),
      pending: row['sync_state'] != 'synced',
      exists: true,
    );
  }

  Future<void> saveSettings(
    AppSettings settings, {
    DateTime? updatedAt,
    bool pending = true,
  }) async {
    final savedAt = (updatedAt ?? DateTime.now()).toUtc();
    if (kIsWeb) {
      _webSettings = settings;
      _webSettingsUpdatedAt = savedAt;
      _webSettingsPending = pending;
      _webSettingsExist = true;
      return;
    }
    await _database!.insert('settings', <String, Object?>{
      'key': 'app',
      'value': jsonEncode(settings.toJson()),
      'updated_at': savedAt.toIso8601String(),
      'sync_state': pending ? 'pending' : 'synced',
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<String> exportDirectory() async {
    if (kIsWeb) return '';
    final base = await getApplicationDocumentsDirectory();
    final directory = Directory(p.join(base.path, 'DailyDashboard', 'exports'));
    await directory.create(recursive: true);
    return directory.path;
  }
}
