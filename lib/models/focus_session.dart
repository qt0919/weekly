class FocusSession {
  final String date; // YYYY-MM-DD
  final int startTime; // milliseconds since epoch
  final int? endTime; // milliseconds since epoch, null if still running
  final int? pausedDuration; // total paused time in milliseconds
  final bool isRunning;
  final bool isPaused;

  FocusSession({
    required this.date,
    required this.startTime,
    this.endTime,
    this.pausedDuration,
    this.isRunning = true,
    this.isPaused = false,
  });

  factory FocusSession.start(String date) {
    return FocusSession(
      date: date,
      startTime: DateTime.now().millisecondsSinceEpoch,
      pausedDuration: 0,
      isRunning: true,
      isPaused: false,
    );
  }

  FocusSession copyWith({
    String? date,
    int? startTime,
    int? endTime,
    int? pausedDuration,
    bool? isRunning,
    bool? isPaused,
  }) {
    return FocusSession(
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      pausedDuration: pausedDuration ?? this.pausedDuration,
      isRunning: isRunning ?? this.isRunning,
      isPaused: isPaused ?? this.isPaused,
    );
  }

  // Get total duration in minutes (excluding paused time)
  int get totalMinutes {
    if (endTime == null) {
      // Still running
      final now = DateTime.now().millisecondsSinceEpoch;
      final elapsed = now - startTime - (pausedDuration ?? 0);
      return (elapsed / 1000 / 60).floor();
    } else {
      // Completed
      final elapsed = endTime! - startTime - (pausedDuration ?? 0);
      return (elapsed / 1000 / 60).floor();
    }
  }

  // Get formatted duration "2h 30m"
  String get formattedDuration {
    final minutes = totalMinutes;
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    
    if (hours > 0) {
      return '${hours}h ${mins}m';
    } else {
      return '${mins}m';
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'startTime': startTime,
      'endTime': endTime,
      'pausedDuration': pausedDuration,
      'isRunning': isRunning ? 1 : 0,
      'isPaused': isPaused ? 1 : 0,
    };
  }

  factory FocusSession.fromJson(Map<String, dynamic> json) {
    return FocusSession(
      date: json['date'] as String,
      startTime: json['startTime'] as int,
      endTime: json['endTime'] as int?,
      pausedDuration: json['pausedDuration'] as int?,
      isRunning: (json['isRunning'] as int) == 1,
      isPaused: (json['isPaused'] as int) == 1,
    );
  }
}
