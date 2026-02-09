import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/day_log.dart';
import '../models/week_summary.dart';
import '../models/user_settings.dart';
import '../models/weekly_goal.dart';
import '../services/storage_service.dart';
import '../services/ai_service.dart';
import '../utils/date_utils.dart' as date_utils;

// ==================== Service Providers ====================

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService.instance;
});

final aiServiceProvider = Provider<AiService>((ref) {
  // API key is injected at build time via --dart-define=GROQ_API_KEY=your_key
  // Example: flutter run --dart-define=GROQ_API_KEY=gsk_xxx
  const groqApiKey = String.fromEnvironment('GROQ_API_KEY');

  if (groqApiKey.isNotEmpty) {
    return GroqService(apiKey: groqApiKey);
  }

  // Fallback to mock service when no API key is provided
  return MockAiService();
});

// ==================== Settings Providers ====================

final userSettingsProvider = FutureProvider<UserSettings?>((ref) async {
  final storage = ref.watch(storageServiceProvider);
  return await storage.getSettings();
});

final hasCompletedOnboardingProvider = FutureProvider<bool>((ref) async {
  final storage = ref.watch(storageServiceProvider);
  return await storage.hasSettings();
});

// ==================== DayLog Providers ====================

final dayLogProvider = FutureProvider.family<DayLog?, String>((ref, date) async {
  final storage = ref.watch(storageServiceProvider);
  return await storage.getDayLogByDate(date);
});

final currentWeekLogsProvider = FutureProvider<List<DayLog>>((ref) async {
  final storage = ref.watch(storageServiceProvider);
  final weekStart = date_utils.DateUtils.getCurrentWeekStart();
  final weekEnd = date_utils.DateUtils.getCurrentWeekEnd();
  return await storage.getDayLogsBetweenDates(weekStart, weekEnd);
});

final weekLogsProvider = FutureProvider.family<List<DayLog>, ({String start, String end})>(
  (ref, week) async {
    final storage = ref.watch(storageServiceProvider);
    return await storage.getDayLogsBetweenDates(week.start, week.end);
  },
);

// ==================== WeekSummary Providers ====================

final currentWeekSummaryProvider = FutureProvider<WeekSummary?>((ref) async {
  final storage = ref.watch(storageServiceProvider);
  final weekStart = date_utils.DateUtils.getCurrentWeekStart();
  final weekEnd = date_utils.DateUtils.getCurrentWeekEnd();
  return await storage.getWeekSummaryByWeek(weekStart, weekEnd);
});

final weekSummaryProvider = FutureProvider.family<WeekSummary?, ({String start, String end})>(
  (ref, week) async {
    final storage = ref.watch(storageServiceProvider);
    return await storage.getWeekSummaryByWeek(week.start, week.end);
  },
);

// ==================== WeeklyGoal Providers ====================

final currentWeeklyGoalProvider = FutureProvider<WeeklyGoal?>((ref) async {
  final storage = ref.watch(storageServiceProvider);
  final weekStart = date_utils.DateUtils.getCurrentWeekStart();
  final weekEnd = date_utils.DateUtils.getCurrentWeekEnd();
  return await storage.getWeeklyGoalByWeek(weekStart, weekEnd);
});

final weeklyGoalProvider = FutureProvider.family<WeeklyGoal?, ({String start, String end})>(
  (ref, week) async {
    final storage = ref.watch(storageServiceProvider);
    return await storage.getWeeklyGoalByWeek(week.start, week.end);
  },
);

// ==================== Actions (StateNotifier Controllers) ====================

class SettingsController extends StateNotifier<AsyncValue<UserSettings?>> {
  SettingsController(this.ref) : super(const AsyncValue.loading()) {
    _loadSettings();
  }

  final Ref ref;

  Future<void> _loadSettings() async {
    state = const AsyncValue.loading();
    try {
      final storage = ref.read(storageServiceProvider);
      final settings = await storage.getSettings();
      state = AsyncValue.data(settings);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> saveSettings(UserSettings settings) async {
    state = const AsyncValue.loading();
    try {
      final storage = ref.read(storageServiceProvider);
      await storage.insertOrUpdateSettings(settings);
      state = AsyncValue.data(settings);
      // Refresh related providers
      ref.invalidate(userSettingsProvider);
      ref.invalidate(hasCompletedOnboardingProvider);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> updateMinDailyFocusMinutes(int minutes) async {
    final currentSettings = state.value ?? UserSettings.defaultSettings();
    await saveSettings(currentSettings.copyWith(minDailyFocusMinutes: minutes));
  }
}

final settingsControllerProvider =
    StateNotifierProvider<SettingsController, AsyncValue<UserSettings?>>(
  (ref) => SettingsController(ref),
);

class DayLogController extends StateNotifier<AsyncValue<void>> {
  DayLogController(this.ref) : super(const AsyncValue.data(null));

  final Ref ref;

  Future<void> saveDayLog(DayLog log) async {
    state = const AsyncValue.loading();
    try {
      final storage = ref.read(storageServiceProvider);
      
      if (log.id != null) {
        await storage.updateDayLog(log);
      } else {
        await storage.insertDayLog(log);
      }
      
      state = const AsyncValue.data(null);
      
      // Invalidate related providers
      ref.invalidate(dayLogProvider(log.date));
      ref.invalidate(currentWeekLogsProvider);
      ref.invalidate(currentWeekSummaryProvider);
      
      // Also invalidate the family provider for current week
      final weekStart = date_utils.DateUtils.getCurrentWeekStart();
      final weekEnd = date_utils.DateUtils.getCurrentWeekEnd();
      ref.invalidate(weekLogsProvider((start: weekStart, end: weekEnd)));
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> deleteDayLog(int id, String date) async {
    state = const AsyncValue.loading();
    try {
      final storage = ref.read(storageServiceProvider);
      await storage.deleteDayLog(id, date);
      state = const AsyncValue.data(null);
      
      // Invalidate related providers
      ref.invalidate(dayLogProvider(date));
      ref.invalidate(currentWeekLogsProvider);
      ref.invalidate(currentWeekSummaryProvider);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

final dayLogControllerProvider =
    StateNotifierProvider<DayLogController, AsyncValue<void>>(
  (ref) => DayLogController(ref),
);

class WeekSummaryController extends StateNotifier<AsyncValue<WeekSummary?>> {
  WeekSummaryController(this.ref) : super(const AsyncValue.data(null));

  final Ref ref;

  Future<WeekSummary> generateSummary(String weekStart, String weekEnd) async {
    state = const AsyncValue.loading();
    try {
      final storage = ref.read(storageServiceProvider);
      final aiService = ref.read(aiServiceProvider);
      
      // Get logs for the week
      final logs = await storage.getDayLogsBetweenDates(weekStart, weekEnd);
      
      // Get user settings
      final settings = await storage.getSettings() ?? UserSettings.defaultSettings();
      
      // Generate AI summary
      final draft = await aiService.generateWeeklySummary(
        logs: logs,
        settings: settings,
      );
      
      // Create WeekSummary from draft
      final summary = WeekSummary.create(
        weekStart: weekStart,
        weekEnd: weekEnd,
        totalFocusMinutes: draft.totalFocusMinutes,
        aiSummary: draft.aiSummary,
        aiHighlights: draft.aiHighlights,
        aiStruggles: draft.aiStruggles,
        aiNextWeekPlan: draft.aiNextWeekPlan,
      );
      
      // Save to database
      await storage.insertWeekSummary(summary);
      
      state = AsyncValue.data(summary);
      
      // Invalidate related providers
      ref.invalidate(currentWeekSummaryProvider);
      ref.invalidate(weekSummaryProvider((start: weekStart, end: weekEnd)));
      
      return summary;
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  Future<WeekSummary> regenerateSummary(WeekSummary existingSummary) async {
    return await generateSummary(
      existingSummary.weekStart,
      existingSummary.weekEnd,
    );
  }

  Future<WeekSummary> saveManualSummary({
    required String weekStart,
    required String weekEnd,
    required int totalFocusMinutes,
    required String aiSummary,
    String? aiHighlights,
    String? aiStruggles,
    required String aiNextWeekPlan,
  }) async {
    try {
      final storage = ref.read(storageServiceProvider);

      final summary = WeekSummary.create(
        weekStart: weekStart,
        weekEnd: weekEnd,
        totalFocusMinutes: totalFocusMinutes,
        aiSummary: aiSummary,
        aiHighlights: (aiHighlights?.trim().isEmpty ?? true) ? null : aiHighlights,
        aiStruggles: (aiStruggles?.trim().isEmpty ?? true) ? null : aiStruggles,
        aiNextWeekPlan: aiNextWeekPlan,
      );

      await storage.insertWeekSummary(summary);

      state = AsyncValue.data(summary);

      ref.invalidate(currentWeekSummaryProvider);
      ref.invalidate(weekSummaryProvider((start: weekStart, end: weekEnd)));

      return summary;
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }
}

final weekSummaryControllerProvider =
    StateNotifierProvider<WeekSummaryController, AsyncValue<WeekSummary?>>(
  (ref) => WeekSummaryController(ref),
);

class WeeklyGoalController extends StateNotifier<AsyncValue<WeeklyGoal?>> {
  WeeklyGoalController(this.ref) : super(const AsyncValue.data(null));

  final Ref ref;

  Future<WeeklyGoal> createWeeklyGoal({
    required String goalDescription,
    required String weekStart,
    required String weekEnd,
    int dailyWorkHours = 2,
  }) async {
    state = const AsyncValue.loading();
    try {
      final storage = ref.read(storageServiceProvider);
      final aiService = ref.read(aiServiceProvider);
      
      // Get AI to break down the goal with work hours
      final breakdown = await aiService.breakdownWeeklyGoalWithHours(
        goalDescription: goalDescription,
        dailyWorkHours: dailyWorkHours,
      );
      
      // Create weekly goal
      final goal = WeeklyGoal.create(
        weekStart: weekStart,
        weekEnd: weekEnd,
        goalDescription: goalDescription,
        dailyTasks: breakdown.dailyTasks,
        dailyWorkHours: dailyWorkHours,
      );
      
      // Save to storage
      await storage.insertWeeklyGoal(goal);
      
      state = AsyncValue.data(goal);
      
      // Invalidate related providers
      ref.invalidate(currentWeeklyGoalProvider);
      ref.invalidate(weeklyGoalProvider((start: weekStart, end: weekEnd)));
      
      return goal;
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  Future<void> updateDailyTask({
    required WeeklyGoal goal,
    required int dayIndex,
    required String newTask,
  }) async {
    try {
      final storage = ref.read(storageServiceProvider);
      
      final newTasks = List<String>.from(goal.dailyTasks);
      newTasks[dayIndex] = newTask;
      
      final updatedGoal = goal.copyWith(dailyTasks: newTasks);
      await storage.updateWeeklyGoal(updatedGoal);
      
      state = AsyncValue.data(updatedGoal);
      
      // Invalidate related providers
      ref.invalidate(currentWeeklyGoalProvider);
      ref.invalidate(weeklyGoalProvider((start: goal.weekStart, end: goal.weekEnd)));
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> addAdditionalTask({
    required WeeklyGoal goal,
    required String date,
    required String task,
  }) async {
    try {
      final storage = ref.read(storageServiceProvider);
      
      final newAdditionalTasks = Map<String, List<String>>.from(goal.additionalTasks);
      if (!newAdditionalTasks.containsKey(date)) {
        newAdditionalTasks[date] = [];
      }
      newAdditionalTasks[date]!.add(task);
      
      final updatedGoal = goal.copyWith(additionalTasks: newAdditionalTasks);
      await storage.updateWeeklyGoal(updatedGoal);
      
      state = AsyncValue.data(updatedGoal);
      
      // Invalidate related providers
      ref.invalidate(currentWeeklyGoalProvider);
      ref.invalidate(weeklyGoalProvider((start: goal.weekStart, end: goal.weekEnd)));
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> addSubtaskToDailyTask({
    required WeeklyGoal goal,
    required int dayIndex,
    required String date,
    required String subtask,
  }) async {
    if (dayIndex < 0 || dayIndex >= goal.dailyTasks.length) {
      return;
    }

    try {
      final storage = ref.read(storageServiceProvider);

      final trimmedSubtask = subtask.trim();
      if (trimmedSubtask.isEmpty) {
        return;
      }

      final updatedTasks = List<String>.from(goal.dailyTasks);
      final currentTask = goal.getTaskForDay(dayIndex);
      final updatedTaskString = currentTask.isEmpty
          ? trimmedSubtask
          : '$currentTask::$trimmedSubtask';
      updatedTasks[dayIndex] = updatedTaskString;

      final existingSubtasks = goal.getStructuredTask(dayIndex).subtasks.length;
      final updatedSubtaskStatus = Map<String, List<bool>>.from(goal.subtaskCompletionStatus);
      final currentStatus = goal.getSubtaskCompletion(date, existingSubtasks);
      final newStatus = List<bool>.from(currentStatus)..add(false);
      updatedSubtaskStatus[date] = newStatus;

      final updatedGoal = goal.copyWith(
        dailyTasks: updatedTasks,
        subtaskCompletionStatus: updatedSubtaskStatus,
      );

      await storage.updateWeeklyGoal(updatedGoal);

      state = AsyncValue.data(updatedGoal);

      ref.invalidate(currentWeeklyGoalProvider);
      ref.invalidate(weeklyGoalProvider((start: goal.weekStart, end: goal.weekEnd)));
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> removeAdditionalTask({
    required WeeklyGoal goal,
    required String date,
    required int taskIndex,
  }) async {
    try {
      final storage = ref.read(storageServiceProvider);
      
      final newAdditionalTasks = Map<String, List<String>>.from(goal.additionalTasks);
      if (newAdditionalTasks.containsKey(date) && taskIndex < newAdditionalTasks[date]!.length) {
        newAdditionalTasks[date]!.removeAt(taskIndex);
        if (newAdditionalTasks[date]!.isEmpty) {
          newAdditionalTasks.remove(date);
        }
      }
      
      final updatedGoal = goal.copyWith(additionalTasks: newAdditionalTasks);
      await storage.updateWeeklyGoal(updatedGoal);
      
      state = AsyncValue.data(updatedGoal);
      
      // Invalidate related providers
      ref.invalidate(currentWeeklyGoalProvider);
      ref.invalidate(weeklyGoalProvider((start: goal.weekStart, end: goal.weekEnd)));
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> toggleTaskCompletion({
    required WeeklyGoal goal,
    required String date,
  }) async {
    try {
      final storage = ref.read(storageServiceProvider);
      
      // Toggle completion status
      final newStatus = Map<String, bool>.from(goal.taskCompletionStatus);
      newStatus[date] = !(newStatus[date] ?? false);
      
      final updatedGoal = goal.copyWith(
        taskCompletionStatus: newStatus,
      );
      
      await storage.updateWeeklyGoal(updatedGoal);
      
      state = AsyncValue.data(updatedGoal);
      
      // Invalidate related providers
      ref.invalidate(currentWeeklyGoalProvider);
      ref.invalidate(weeklyGoalProvider((start: goal.weekStart, end: goal.weekEnd)));
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> toggleSubtaskCompletion({
    required WeeklyGoal goal,
    required String date,
    required int subtaskIndex,
    required int totalSubtasks,
  }) async {
    try {
      final storage = ref.read(storageServiceProvider);
      
      // Get current subtask completion status
      final newSubtaskStatus = Map<String, List<bool>>.from(goal.subtaskCompletionStatus);
      final currentList = goal.getSubtaskCompletion(date, totalSubtasks);
      final newList = List<bool>.from(currentList);
      
      // Toggle the specific subtask
      newList[subtaskIndex] = !newList[subtaskIndex];
      newSubtaskStatus[date] = newList;
      
      final updatedGoal = goal.copyWith(
        subtaskCompletionStatus: newSubtaskStatus,
      );
      
      await storage.updateWeeklyGoal(updatedGoal);
      
      state = AsyncValue.data(updatedGoal);
      
      // Invalidate related providers
      ref.invalidate(currentWeeklyGoalProvider);
      ref.invalidate(weeklyGoalProvider((start: goal.weekStart, end: goal.weekEnd)));
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<String> completeWeeklyGoal(WeeklyGoal goal) async {
    try {
      final storage = ref.read(storageServiceProvider);
      final aiService = ref.read(aiServiceProvider);
      
      // Get logs for the week
      final logs = await storage.getDayLogsBetweenDates(
        goal.weekStart,
        goal.weekEnd,
      );
      
      // Generate AI feedback
      final feedback = await aiService.generateGoalFeedback(
        goal: goal,
        logs: logs,
      );
      
      // Update goal with feedback and completion time
      final completedGoal = goal.copyWith(
        feedbackMessage: feedback,
        completedAt: DateTime.now().millisecondsSinceEpoch,
      );
      
      await storage.updateWeeklyGoal(completedGoal);
      
      state = AsyncValue.data(completedGoal);
      
      // Invalidate related providers
      ref.invalidate(currentWeeklyGoalProvider);
      ref.invalidate(weeklyGoalProvider((start: goal.weekStart, end: goal.weekEnd)));
      
      return feedback;
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }
}

final weeklyGoalControllerProvider =
    StateNotifierProvider<WeeklyGoalController, AsyncValue<WeeklyGoal?>>(
  (ref) => WeeklyGoalController(ref),
);

// ==================== Utility Providers ====================

final clearAllDataProvider = FutureProvider<void>((ref) async {
  final storage = ref.read(storageServiceProvider);
  await storage.clearAllData();
  
  // Invalidate all providers
  ref.invalidate(userSettingsProvider);
  ref.invalidate(hasCompletedOnboardingProvider);
  ref.invalidate(currentWeekLogsProvider);
  ref.invalidate(currentWeekSummaryProvider);
});
