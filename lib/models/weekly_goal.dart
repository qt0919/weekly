class WeeklyGoal {
  final int? id;
  final String weekStart; // YYYY-MM-DD format (Monday)
  final String weekEnd; // YYYY-MM-DD format (Sunday)
  final String goalDescription; // What user wants to achieve
  final List<String> dailyTasks; // AI-generated daily tasks (can be edited)
  final Map<String, List<String>> additionalTasks; // date -> list of extra tasks
  final Map<String, bool> taskCompletionStatus; // date -> completed
  final Map<String, List<bool>> subtaskCompletionStatus; // date -> list of subtask completion
  final String? feedbackMessage; // AI feedback at week end
  final int createdAt; // timestamp in milliseconds
  final int? completedAt; // timestamp when week ended
  final int dailyWorkHours; // How many hours per day user wants to work

  WeeklyGoal({
    this.id,
    required this.weekStart,
    required this.weekEnd,
    required this.goalDescription,
    required this.dailyTasks,
    this.additionalTasks = const {},
    required this.taskCompletionStatus,
    this.subtaskCompletionStatus = const {},
    this.feedbackMessage,
    required this.createdAt,
    this.completedAt,
    this.dailyWorkHours = 2,
  });

  // Create a new WeeklyGoal
  factory WeeklyGoal.create({
    required String weekStart,
    required String weekEnd,
    required String goalDescription,
    required List<String> dailyTasks,
    int dailyWorkHours = 2,
  }) {
    return WeeklyGoal(
      weekStart: weekStart,
      weekEnd: weekEnd,
      goalDescription: goalDescription,
      dailyTasks: dailyTasks,
      taskCompletionStatus: {},
      subtaskCompletionStatus: {},
      createdAt: DateTime.now().millisecondsSinceEpoch,
      dailyWorkHours: dailyWorkHours,
    );
  }

  // Copy with method
  WeeklyGoal copyWith({
    int? id,
    String? weekStart,
    String? weekEnd,
    String? goalDescription,
    List<String>? dailyTasks,
    Map<String, List<String>>? additionalTasks,
    Map<String, bool>? taskCompletionStatus,
    Map<String, List<bool>>? subtaskCompletionStatus,
    String? feedbackMessage,
    int? createdAt,
    int? completedAt,
    int? dailyWorkHours,
  }) {
    return WeeklyGoal(
      id: id ?? this.id,
      weekStart: weekStart ?? this.weekStart,
      weekEnd: weekEnd ?? this.weekEnd,
      goalDescription: goalDescription ?? this.goalDescription,
      dailyTasks: dailyTasks ?? this.dailyTasks,
      additionalTasks: additionalTasks ?? this.additionalTasks,
      taskCompletionStatus: taskCompletionStatus ?? this.taskCompletionStatus,
      subtaskCompletionStatus: subtaskCompletionStatus ?? this.subtaskCompletionStatus,
      feedbackMessage: feedbackMessage ?? this.feedbackMessage,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      dailyWorkHours: dailyWorkHours ?? this.dailyWorkHours,
    );
  }

  // Convert to Map for storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'weekStart': weekStart,
      'weekEnd': weekEnd,
      'goalDescription': goalDescription,
      'dailyTasks': dailyTasks.join('|||'), // Use delimiter to store list
      'additionalTasks': _encodeAdditionalTasks(additionalTasks),
      'taskCompletionStatus': _encodeTaskStatus(taskCompletionStatus),
      'subtaskCompletionStatus': _encodeSubtaskStatus(subtaskCompletionStatus),
      'feedbackMessage': feedbackMessage,
      'createdAt': createdAt,
      'completedAt': completedAt,
      'dailyWorkHours': dailyWorkHours,
    };
  }

  // Create from Map
  factory WeeklyGoal.fromMap(Map<String, dynamic> map) {
    return WeeklyGoal(
      id: map['id'] as int?,
      weekStart: map['weekStart'] as String,
      weekEnd: map['weekEnd'] as String,
      goalDescription: map['goalDescription'] as String,
      dailyTasks: (map['dailyTasks'] as String).split('|||'),
      additionalTasks: _decodeAdditionalTasks(map['additionalTasks'] as String?),
      taskCompletionStatus: _decodeTaskStatus(map['taskCompletionStatus'] as String?),
      subtaskCompletionStatus: _decodeSubtaskStatus(map['subtaskCompletionStatus'] as String?),
      feedbackMessage: map['feedbackMessage'] as String?,
      createdAt: map['createdAt'] as int,
      completedAt: map['completedAt'] as int?,
      dailyWorkHours: (map['dailyWorkHours'] as int?) ?? 2,
    );
  }

  // Helper to encode additional tasks map
  static String _encodeAdditionalTasks(Map<String, List<String>> tasks) {
    if (tasks.isEmpty) return '';
    return tasks.entries
        .map((e) => '${e.key}::${e.value.join('~~~')}')
        .join('|||');
  }

  // Helper to decode additional tasks
  static Map<String, List<String>> _decodeAdditionalTasks(String? encoded) {
    if (encoded == null || encoded.isEmpty) return {};
    return Map.fromEntries(
      encoded.split('|||').map((entry) {
        final parts = entry.split('::');
        return MapEntry(parts[0], parts[1].split('~~~'));
      }),
    );
  }

  // Helper to encode task status map to string
  static String _encodeTaskStatus(Map<String, bool> status) {
    if (status.isEmpty) return '';
    return status.entries
        .map((e) => '${e.key}:${e.value ? '1' : '0'}')
        .join('|||');
  }

  // Helper to decode task status string to map
  static Map<String, bool> _decodeTaskStatus(String? encoded) {
    if (encoded == null || encoded.isEmpty) return {};
    return Map.fromEntries(
      encoded.split('|||').map((entry) {
        final parts = entry.split(':');
        return MapEntry(parts[0], parts[1] == '1');
      }),
    );
  }

  // Helper to encode subtask status map to string
  static String _encodeSubtaskStatus(Map<String, List<bool>> status) {
    if (status.isEmpty) return '';
    return status.entries
        .map((e) => '${e.key}:${e.value.map((v) => v ? '1' : '0').join(',')}')
        .join('|||');
  }

  // Helper to decode subtask status string to map
  static Map<String, List<bool>> _decodeSubtaskStatus(String? encoded) {
    if (encoded == null || encoded.isEmpty) return {};
    return Map.fromEntries(
      encoded.split('|||').map((entry) {
        final parts = entry.split(':');
        return MapEntry(parts[0], parts[1].split(',').map((v) => v == '1').toList());
      }),
    );
  }

  // Calculate completion rate based on all tasks
  double get completionRate {
    final totalDays = 7;
    if (taskCompletionStatus.isEmpty) return 0.0;
    
    // Count unique dates that have at least one task completed
    final completedDays = taskCompletionStatus.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toSet()
        .length;
    
    return completedDays / totalDays;
  }

  // Check if task is completed for a date
  bool isTaskCompleted(String date) {
    return taskCompletionStatus[date] ?? false;
  }

  // Get task for a specific day (0 = Monday, 6 = Sunday)
  String getTaskForDay(int dayIndex) {
    if (dayIndex < 0 || dayIndex >= dailyTasks.length) {
      return '今日无任务';
    }
    return dailyTasks[dayIndex];
  }

  // Get additional tasks for a date
  List<String> getAdditionalTasks(String date) {
    return additionalTasks[date] ?? [];
  }

  // Get all tasks for a date (main + additional)
  List<String> getAllTasksForDate(String date, int dayIndex) {
    final tasks = <String>[];
    if (dayIndex >= 0 && dayIndex < dailyTasks.length) {
      tasks.add(dailyTasks[dayIndex]);
    }
    tasks.addAll(getAdditionalTasks(date));
    return tasks;
  }

  // Check if all tasks are completed (for early finish detection)
  bool get isFullyCompleted {
    return taskCompletionStatus.values.where((v) => v).length >= 7;
  }

  // Get subtask completion for a specific date
  List<bool> getSubtaskCompletion(String date, int subtaskCount) {
    if (subtaskCompletionStatus.containsKey(date)) {
      final existing = subtaskCompletionStatus[date]!;
      // Ensure the list has the correct length
      if (existing.length == subtaskCount) return existing;
      // If length mismatch, create new list
      return List.generate(subtaskCount, (i) => i < existing.length ? existing[i] : false);
    }
    return List.generate(subtaskCount, (_) => false);
  }

  // Check if a specific subtask is completed
  bool isSubtaskCompleted(String date, int subtaskIndex) {
    if (!subtaskCompletionStatus.containsKey(date)) return false;
    final list = subtaskCompletionStatus[date]!;
    if (subtaskIndex >= list.length) return false;
    return list[subtaskIndex];
  }

  // Helper to parse structured task string
  DailyTaskInfo getStructuredTask(int dayIndex) {
    final taskStr = getTaskForDay(dayIndex);
    final parts = taskStr.split('::');
    if (parts.length > 1) {
      return DailyTaskInfo(
        title: parts[0],
        subtasks: parts.sublist(1),
      );
    }
    return DailyTaskInfo(title: taskStr, subtasks: []);
  }
}

class DailyTaskInfo {
  final String title;
  final List<String> subtasks;

  DailyTaskInfo({required this.title, required this.subtasks});
}
