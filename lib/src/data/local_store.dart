import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:universal_io/io.dart';

import '../models/life_record.dart';

class LocalStore {
  Database? _database;
  final List<LifeRecord> _webRecords = <LifeRecord>[];
  AppSettings _webSettings = const AppSettings();

  Future<void> open() async {
    if (kIsWeb) return;
    if (Platform.isWindows || Platform.isLinux) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    final base = await getApplicationSupportDirectory();
    await base.create(recursive: true);
    _database = await openDatabase(
      p.join(base.path, 'daily_dashboard.sqlite'),
      version: 1,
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
            updated_at TEXT NOT NULL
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
    );
  }

  Future<List<LifeRecord>> allRecords() async {
    if (kIsWeb) return List<LifeRecord>.from(_webRecords);
    final rows = await _database!.query(
      'records',
      where: 'deleted_at IS NULL',
      orderBy: 'occurred_at DESC',
    );
    return rows.map(LifeRecord.fromDatabase).toList();
  }

  Future<void> saveRecord(LifeRecord record) async {
    if (kIsWeb) {
      _webRecords.removeWhere((item) => item.id == record.id);
      if (record.deletedAt == null) _webRecords.add(record);
      return;
    }
    await _database!.transaction((txn) async {
      await txn.insert(
        'records',
        record.toDatabase(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await txn.insert('sync_queue', <String, Object?>{
        'record_id': record.id,
        'operation': record.deletedAt == null ? 'upsert' : 'delete',
        'queued_at': DateTime.now().toUtc().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    });
  }

  Future<AppSettings> loadSettings() async {
    if (kIsWeb) return _webSettings;
    final rows = await _database!.query(
      'settings',
      where: 'key = ?',
      whereArgs: <Object?>['app'],
    );
    if (rows.isEmpty) return const AppSettings();
    return AppSettings.fromJson(
      jsonDecode(rows.first['value']! as String) as Map<String, dynamic>,
    );
  }

  Future<void> saveSettings(AppSettings settings) async {
    if (kIsWeb) {
      _webSettings = settings;
      return;
    }
    await _database!.insert('settings', <String, Object?>{
      'key': 'app',
      'value': jsonEncode(settings.toJson()),
      'updated_at': DateTime.now().toUtc().toIso8601String(),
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
