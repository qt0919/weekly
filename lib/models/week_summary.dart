class WeekSummary {
  final int? id;
  final String weekStart; // YYYY-MM-DD format (Monday)
  final String weekEnd; // YYYY-MM-DD format (Sunday)
  final int totalFocusMinutes;
  final String aiSummary; // Main weekly reflection
  final String? aiHighlights; // Improvements / wins
  final String? aiStruggles; // Problems / obstacles
  final String aiNextWeekPlan; // Concrete plan for next week
  final int generatedAt; // timestamp in milliseconds

  WeekSummary({
    this.id,
    required this.weekStart,
    required this.weekEnd,
    required this.totalFocusMinutes,
    required this.aiSummary,
    this.aiHighlights,
    this.aiStruggles,
    required this.aiNextWeekPlan,
    required this.generatedAt,
  });

  // Create a new WeekSummary with current timestamp
  factory WeekSummary.create({
    required String weekStart,
    required String weekEnd,
    required int totalFocusMinutes,
    required String aiSummary,
    String? aiHighlights,
    String? aiStruggles,
    required String aiNextWeekPlan,
  }) {
    return WeekSummary(
      weekStart: weekStart,
      weekEnd: weekEnd,
      totalFocusMinutes: totalFocusMinutes,
      aiSummary: aiSummary,
      aiHighlights: aiHighlights,
      aiStruggles: aiStruggles,
      aiNextWeekPlan: aiNextWeekPlan,
      generatedAt: DateTime.now().millisecondsSinceEpoch,
    );
  }

  // Copy with method
  WeekSummary copyWith({
    int? id,
    String? weekStart,
    String? weekEnd,
    int? totalFocusMinutes,
    String? aiSummary,
    String? aiHighlights,
    String? aiStruggles,
    String? aiNextWeekPlan,
    int? generatedAt,
  }) {
    return WeekSummary(
      id: id ?? this.id,
      weekStart: weekStart ?? this.weekStart,
      weekEnd: weekEnd ?? this.weekEnd,
      totalFocusMinutes: totalFocusMinutes ?? this.totalFocusMinutes,
      aiSummary: aiSummary ?? this.aiSummary,
      aiHighlights: aiHighlights ?? this.aiHighlights,
      aiStruggles: aiStruggles ?? this.aiStruggles,
      aiNextWeekPlan: aiNextWeekPlan ?? this.aiNextWeekPlan,
      generatedAt: generatedAt ?? this.generatedAt,
    );
  }

  // Convert to Map for database storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'weekStart': weekStart,
      'weekEnd': weekEnd,
      'totalFocusMinutes': totalFocusMinutes,
      'aiSummary': aiSummary,
      'aiHighlights': aiHighlights,
      'aiStruggles': aiStruggles,
      'aiNextWeekPlan': aiNextWeekPlan,
      'generatedAt': generatedAt,
    };
  }

  // Create from Map (database)
  factory WeekSummary.fromMap(Map<String, dynamic> map) {
    return WeekSummary(
      id: map['id'] as int?,
      weekStart: map['weekStart'] as String,
      weekEnd: map['weekEnd'] as String,
      totalFocusMinutes: map['totalFocusMinutes'] as int,
      aiSummary: map['aiSummary'] as String,
      aiHighlights: map['aiHighlights'] as String?,
      aiStruggles: map['aiStruggles'] as String?,
      aiNextWeekPlan: map['aiNextWeekPlan'] as String,
      generatedAt: map['generatedAt'] as int,
    );
  }

  // Get formatted total focus time (e.g., "12h 30m")
  String get formattedTotalFocusTime {
    final hours = totalFocusMinutes ~/ 60;
    final minutes = totalFocusMinutes % 60;
    
    if (hours == 0) {
      return '${minutes}min';
    } else if (minutes == 0) {
      return '${hours}h';
    } else {
      return '${hours}h ${minutes}min';
    }
  }
}
