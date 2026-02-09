import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/day_log.dart';
import '../models/week_summary.dart';
import '../models/user_settings.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class DatabaseService {
  static final DatabaseService instance = DatabaseService._internal();
  static Database? _database;

  DatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    // For web, use a simpler path
    final String path;
    if (kIsWeb) {
      path = 'weekly_web.db';
    } else {
      final dbPath = await getDatabasesPath();
      path = join(dbPath, 'weekly.db');
    }

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Create day_logs table
    await db.execute('''
      CREATE TABLE day_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL UNIQUE,
        focusMinutes INTEGER NOT NULL,
        mood TEXT NOT NULL,
        summary TEXT,
        notes TEXT,
        createdAt INTEGER NOT NULL,
        updatedAt INTEGER NOT NULL
      )
    ''');

    // Create week_summaries table
    await db.execute('''
      CREATE TABLE week_summaries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        weekStart TEXT NOT NULL,
        weekEnd TEXT NOT NULL,
        totalFocusMinutes INTEGER NOT NULL,
        aiSummary TEXT NOT NULL,
        aiHighlights TEXT,
        aiStruggles TEXT,
        aiNextWeekPlan TEXT NOT NULL,
        generatedAt INTEGER NOT NULL,
        UNIQUE(weekStart, weekEnd)
      )
    ''');

    // Create user_settings table
    await db.execute('''
      CREATE TABLE user_settings (
        id INTEGER PRIMARY KEY,
        minDailyFocusMinutes INTEGER NOT NULL
      )
    ''');
  }

  // ==================== DayLog Operations ====================

  Future<int> insertDayLog(DayLog log) async {
    final db = await database;
    return await db.insert(
      'day_logs',
      log.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateDayLog(DayLog log) async {
    final db = await database;
    return await db.update(
      'day_logs',
      log.toMap(),
      where: 'id = ?',
      whereArgs: [log.id],
    );
  }

  Future<DayLog?> getDayLogByDate(String date) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'day_logs',
      where: 'date = ?',
      whereArgs: [date],
    );

    if (maps.isEmpty) return null;
    return DayLog.fromMap(maps.first);
  }

  Future<List<DayLog>> getDayLogsBetweenDates(
    String startDate,
    String endDate,
  ) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'day_logs',
      where: 'date >= ? AND date <= ?',
      whereArgs: [startDate, endDate],
      orderBy: 'date ASC',
    );

    return maps.map((map) => DayLog.fromMap(map)).toList();
  }

  Future<List<DayLog>> getAllDayLogs() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'day_logs',
      orderBy: 'date DESC',
    );

    return maps.map((map) => DayLog.fromMap(map)).toList();
  }

  Future<int> deleteDayLog(int id) async {
    final db = await database;
    return await db.delete(
      'day_logs',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==================== WeekSummary Operations ====================

  Future<int> insertWeekSummary(WeekSummary summary) async {
    final db = await database;
    return await db.insert(
      'week_summaries',
      summary.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateWeekSummary(WeekSummary summary) async {
    final db = await database;
    return await db.update(
      'week_summaries',
      summary.toMap(),
      where: 'id = ?',
      whereArgs: [summary.id],
    );
  }

  Future<WeekSummary?> getWeekSummaryByWeek(
    String weekStart,
    String weekEnd,
  ) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'week_summaries',
      where: 'weekStart = ? AND weekEnd = ?',
      whereArgs: [weekStart, weekEnd],
    );

    if (maps.isEmpty) return null;
    return WeekSummary.fromMap(maps.first);
  }

  Future<List<WeekSummary>> getAllWeekSummaries() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'week_summaries',
      orderBy: 'weekStart DESC',
    );

    return maps.map((map) => WeekSummary.fromMap(map)).toList();
  }

  Future<int> deleteWeekSummary(int id) async {
    final db = await database;
    return await db.delete(
      'week_summaries',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==================== UserSettings Operations ====================

  Future<int> insertOrUpdateSettings(UserSettings settings) async {
    final db = await database;
    return await db.insert(
      'user_settings',
      settings.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<UserSettings?> getSettings() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'user_settings',
      where: 'id = 0',
    );

    if (maps.isEmpty) return null;
    return UserSettings.fromMap(maps.first);
  }

  Future<bool> hasSettings() async {
    final settings = await getSettings();
    return settings != null;
  }

  // ==================== Utility Operations ====================

  Future<void> clearAllData() async {
    final db = await database;
    await db.delete('day_logs');
    await db.delete('week_summaries');
    await db.delete('user_settings');
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
