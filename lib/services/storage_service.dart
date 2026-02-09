import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/day_log.dart';
import '../models/week_summary.dart';
import '../models/user_settings.dart';
import '../models/weekly_goal.dart';

/// Simple storage service using shared_preferences
/// Works on all platforms including web
class StorageService {
  static final StorageService instance = StorageService._internal();
  StorageService._internal();

  static const String _dayLogsKey = 'day_logs';
  static const String _weekSummariesKey = 'week_summaries';
  static const String _weeklyGoalsKey = 'weekly_goals';
  static const String _settingsKey = 'user_settings';

  // ==================== DayLog Operations ====================

  Future<void> insertDayLog(DayLog log) async {
    final prefs = await SharedPreferences.getInstance();
    final logsJson = prefs.getString(_dayLogsKey) ?? '[]';
    final List<dynamic> logsList = json.decode(logsJson);
    
    // Remove existing log for same date if any
    logsList.removeWhere((item) => item['date'] == log.date);
    
    // Add new log
    logsList.add(log.toMap());
    
    await prefs.setString(_dayLogsKey, json.encode(logsList));
  }

  Future<void> updateDayLog(DayLog log) async {
    await insertDayLog(log); // Same as insert for this implementation
  }

  Future<DayLog?> getDayLogByDate(String date) async {
    final prefs = await SharedPreferences.getInstance();
    final logsJson = prefs.getString(_dayLogsKey) ?? '[]';
    final List<dynamic> logsList = json.decode(logsJson);
    
    final logMap = logsList.firstWhere(
      (item) => item['date'] == date,
      orElse: () => null,
    );
    
    return logMap != null ? DayLog.fromMap(logMap) : null;
  }

  Future<List<DayLog>> getDayLogsBetweenDates(
    String startDate,
    String endDate,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final logsJson = prefs.getString(_dayLogsKey) ?? '[]';
    final List<dynamic> logsList = json.decode(logsJson);
    
    final filtered = logsList.where((item) {
      final date = item['date'] as String;
      return date.compareTo(startDate) >= 0 && date.compareTo(endDate) <= 0;
    }).toList();
    
    filtered.sort((a, b) => (a['date'] as String).compareTo(b['date'] as String));
    
    return filtered.map((item) => DayLog.fromMap(item)).toList();
  }

  Future<List<DayLog>> getAllDayLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final logsJson = prefs.getString(_dayLogsKey) ?? '[]';
    final List<dynamic> logsList = json.decode(logsJson);
    
    logsList.sort((a, b) => (b['date'] as String).compareTo(a['date'] as String));
    
    return logsList.map((item) => DayLog.fromMap(item)).toList();
  }

  Future<void> deleteDayLog(int id, String date) async {
    final prefs = await SharedPreferences.getInstance();
    final logsJson = prefs.getString(_dayLogsKey) ?? '[]';
    final List<dynamic> logsList = json.decode(logsJson);
    
    logsList.removeWhere((item) => item['date'] == date);
    
    await prefs.setString(_dayLogsKey, json.encode(logsList));
  }

  // ==================== WeekSummary Operations ====================

  Future<void> insertWeekSummary(WeekSummary summary) async {
    final prefs = await SharedPreferences.getInstance();
    final summariesJson = prefs.getString(_weekSummariesKey) ?? '[]';
    final List<dynamic> summariesList = json.decode(summariesJson);
    
    // Remove existing summary for same week if any
    summariesList.removeWhere((item) => 
      item['weekStart'] == summary.weekStart && item['weekEnd'] == summary.weekEnd
    );
    
    // Add new summary
    summariesList.add(summary.toMap());
    
    await prefs.setString(_weekSummariesKey, json.encode(summariesList));
  }

  Future<void> updateWeekSummary(WeekSummary summary) async {
    await insertWeekSummary(summary); // Same as insert
  }

  Future<WeekSummary?> getWeekSummaryByWeek(
    String weekStart,
    String weekEnd,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final summariesJson = prefs.getString(_weekSummariesKey) ?? '[]';
    final List<dynamic> summariesList = json.decode(summariesJson);
    
    final summaryMap = summariesList.firstWhere(
      (item) => item['weekStart'] == weekStart && item['weekEnd'] == weekEnd,
      orElse: () => null,
    );
    
    return summaryMap != null ? WeekSummary.fromMap(summaryMap) : null;
  }

  Future<List<WeekSummary>> getAllWeekSummaries() async {
    final prefs = await SharedPreferences.getInstance();
    final summariesJson = prefs.getString(_weekSummariesKey) ?? '[]';
    final List<dynamic> summariesList = json.decode(summariesJson);
    
    summariesList.sort((a, b) => 
      (b['weekStart'] as String).compareTo(a['weekStart'] as String)
    );
    
    return summariesList.map((item) => WeekSummary.fromMap(item)).toList();
  }

  Future<void> deleteWeekSummary(int id, String weekStart, String weekEnd) async {
    final prefs = await SharedPreferences.getInstance();
    final summariesJson = prefs.getString(_weekSummariesKey) ?? '[]';
    final List<dynamic> summariesList = json.decode(summariesJson);
    
    summariesList.removeWhere((item) => 
      item['weekStart'] == weekStart && item['weekEnd'] == weekEnd
    );
    
    await prefs.setString(_weekSummariesKey, json.encode(summariesList));
  }

  // ==================== UserSettings Operations ====================

  Future<void> insertOrUpdateSettings(UserSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_settingsKey, json.encode(settings.toMap()));
  }

  Future<UserSettings?> getSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final settingsJson = prefs.getString(_settingsKey);
    
    if (settingsJson == null) return null;
    
    return UserSettings.fromMap(json.decode(settingsJson));
  }

  Future<bool> hasSettings() async {
    final settings = await getSettings();
    return settings != null;
  }

  // ==================== WeeklyGoal Operations ====================

  Future<void> insertWeeklyGoal(WeeklyGoal goal) async {
    final prefs = await SharedPreferences.getInstance();
    final goalsJson = prefs.getString(_weeklyGoalsKey) ?? '[]';
    final List<dynamic> goalsList = json.decode(goalsJson);
    
    // Remove existing goal for same week if any
    goalsList.removeWhere((item) => 
      item['weekStart'] == goal.weekStart && item['weekEnd'] == goal.weekEnd
    );
    
    // Add new goal
    goalsList.add(goal.toMap());
    
    await prefs.setString(_weeklyGoalsKey, json.encode(goalsList));
  }

  Future<void> updateWeeklyGoal(WeeklyGoal goal) async {
    await insertWeeklyGoal(goal); // Same as insert
  }

  Future<WeeklyGoal?> getWeeklyGoalByWeek(
    String weekStart,
    String weekEnd,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final goalsJson = prefs.getString(_weeklyGoalsKey) ?? '[]';
    final List<dynamic> goalsList = json.decode(goalsJson);
    
    final goalMap = goalsList.firstWhere(
      (item) => item['weekStart'] == weekStart && item['weekEnd'] == weekEnd,
      orElse: () => null,
    );
    
    return goalMap != null ? WeeklyGoal.fromMap(goalMap) : null;
  }

  Future<List<WeeklyGoal>> getAllWeeklyGoals() async {
    final prefs = await SharedPreferences.getInstance();
    final goalsJson = prefs.getString(_weeklyGoalsKey) ?? '[]';
    final List<dynamic> goalsList = json.decode(goalsJson);
    
    goalsList.sort((a, b) => 
      (b['weekStart'] as String).compareTo(a['weekStart'] as String)
    );
    
    return goalsList.map((item) => WeeklyGoal.fromMap(item)).toList();
  }

  Future<void> deleteWeeklyGoal(String weekStart, String weekEnd) async {
    final prefs = await SharedPreferences.getInstance();
    final goalsJson = prefs.getString(_weeklyGoalsKey) ?? '[]';
    final List<dynamic> goalsList = json.decode(goalsJson);
    
    goalsList.removeWhere((item) => 
      item['weekStart'] == weekStart && item['weekEnd'] == weekEnd
    );
    
    await prefs.setString(_weeklyGoalsKey, json.encode(goalsList));
  }

  // ==================== Utility Operations ====================

  Future<void> clearAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_dayLogsKey);
    await prefs.remove(_weekSummariesKey);
    await prefs.remove(_weeklyGoalsKey);
    // Don't remove settings - keep user preferences
  }
}
