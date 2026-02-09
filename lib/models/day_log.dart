import 'mood.dart';

class DayLog {
  final int? id;
  final String date; // YYYY-MM-DD format
  final int focusMinutes;
  final Mood mood;
  final String? summary;
  final String? notes;
  final int createdAt; // timestamp in milliseconds
  final int updatedAt; // timestamp in milliseconds

  DayLog({
    this.id,
    required this.date,
    required this.focusMinutes,
    required this.mood,
    this.summary,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  // Create a new DayLog with current timestamps
  factory DayLog.create({
    required String date,
    required int focusMinutes,
    required Mood mood,
    String? summary,
    String? notes,
  }) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return DayLog(
      date: date,
      focusMinutes: focusMinutes,
      mood: mood,
      summary: summary,
      notes: notes,
      createdAt: now,
      updatedAt: now,
    );
  }

  // Copy with method for updates
  DayLog copyWith({
    int? id,
    String? date,
    int? focusMinutes,
    Mood? mood,
    String? summary,
    String? notes,
    int? createdAt,
    int? updatedAt,
  }) {
    return DayLog(
      id: id ?? this.id,
      date: date ?? this.date,
      focusMinutes: focusMinutes ?? this.focusMinutes,
      mood: mood ?? this.mood,
      summary: summary ?? this.summary,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Convert to Map for database storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date,
      'focusMinutes': focusMinutes,
      'mood': mood.name,
      'summary': summary,
      'notes': notes,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  // Create from Map (database)
  factory DayLog.fromMap(Map<String, dynamic> map) {
    return DayLog(
      id: map['id'] as int?,
      date: map['date'] as String,
      focusMinutes: map['focusMinutes'] as int,
      mood: Mood.fromString(map['mood'] as String),
      summary: map['summary'] as String?,
      notes: map['notes'] as String?,
      createdAt: map['createdAt'] as int,
      updatedAt: map['updatedAt'] as int,
    );
  }

  // Get formatted focus time (e.g., "2h 30m")
  String get formattedFocusTime {
    final hours = focusMinutes ~/ 60;
    final minutes = focusMinutes % 60;
    
    if (hours == 0) {
      return '${minutes}m';
    } else if (minutes == 0) {
      return '${hours}h';
    } else {
      return '${hours}h ${minutes}m';
    }
  }
}
